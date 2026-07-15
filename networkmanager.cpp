#include "networkmanager.h"
#include <QNetworkReply>
#include <QNetworkRequest>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonArray>
#include <QClipboard>
#include <QGuiApplication>
#include <QStandardPaths>
#include <QFile>
#include <QDir>
#include <QDateTime>
#include <QUrl>
#include <QByteArray>
#include <QRegularExpression>
#include <QSslConfiguration>
#include <QSslSocket>

#include "secrets.h" // defines GROQ_KEY — see secrets.example.h for the template

NetworkManager::NetworkManager(QObject *parent) : QObject(parent)
{
    manager = new QNetworkAccessManager(this);
    loadAll();
}

void NetworkManager::generate(QString text, QString mode, int saveToEntry)
{
    if (text.trimmed().isEmpty()) return;

    m_isLoading = true;
    emit isLoadingChanged();

    QNetworkRequest request;
    request.setUrl(QUrl("https://api.groq.com/openai/v1/chat/completions"));
    request.setHeader(QNetworkRequest::ContentTypeHeader,
                      QVariant(QString("application/json")));
    request.setRawHeader("Authorization", GROQ_KEY);

    // ✅ Android SSL fix — use default SSL config explicitly
    QSslConfiguration sslConfig = QSslConfiguration::defaultConfiguration();
    sslConfig.setProtocol(QSsl::TlsV1_2OrLater);
    request.setSslConfiguration(sslConfig);

    QString prompt = QString(
                         "Rewrite this for a Facebook comment in %1. "
                         "Keep it natural and catchy. "
                         "Return ONLY the rewritten text, no explanation, no quotes: %2"
                         ).arg(mode, text);

    QJsonObject msg;
    msg["role"]    = "user";
    msg["content"] = prompt;

    QJsonArray msgs;
    msgs.append(msg);

    QJsonObject body;
    body["model"]       = "llama-3.3-70b-versatile";
    body["messages"]    = msgs;
    body["max_tokens"]  = 500;
    body["temperature"] = 0.85;

    QByteArray bytes = QJsonDocument(body).toJson(QJsonDocument::Compact);
    QNetworkReply *reply = manager->post(request, bytes);

    // ✅ Ignore SSL errors on Android (certificates differ per device)
    connect(reply, &QNetworkReply::sslErrors,
            reply, [reply](const QList<QSslError> &) {
                reply->ignoreSslErrors();
            });

    connect(reply, &QNetworkReply::finished, this,
            [this, reply, mode, saveToEntry]() {

                m_isLoading = false;
                emit isLoadingChanged();

                if (reply->error() == QNetworkReply::NoError) {
                    QJsonDocument doc = QJsonDocument::fromJson(reply->readAll());
                    m_lastResult = doc["choices"][0]["message"]["content"]
                                       .toString().trimmed();
                    emit lastResultChanged();

                    if (saveToEntry >= 0 && saveToEntry < m_textEntries.size()) {
                        QVariantMap  entry = m_textEntries[saveToEntry].toMap();
                        QVariantList vars  = entry["variations"].toList();
                        QVariantMap  var;
                        var["text"]      = m_lastResult;
                        var["mode"]      = mode;
                        var["timestamp"] = QDateTime::currentDateTime()
                                               .toString("yyyy-MM-dd hh:mm");
                        vars.append(var);
                        entry["variations"]        = vars;
                        m_textEntries[saveToEntry] = entry;
                        saveTextToDisk();
                        emit textEntriesChanged();
                    }
                } else {
                    QByteArray errBody = reply->readAll();
                    m_lastResult = "Error: " + reply->errorString()
                                   + "\n" + QString::fromUtf8(errBody);
                    emit lastResultChanged();
                }
                reply->deleteLater();
            });
}

void NetworkManager::saveTextEntry(QString name, QString seedText)
{
    QVariantMap entry;
    entry["name"]       = name;
    entry["seedText"]   = seedText;
    entry["variations"] = QVariantList();
    entry["timestamp"]  = QDateTime::currentDateTime().toString("yyyy-MM-dd hh:mm");
    m_textEntries.prepend(entry);
    saveTextToDisk();
    emit textEntriesChanged();
}

void NetworkManager::saveLastResultAsVariation(int entryIndex, QString mode)
{
    if (m_lastResult.isEmpty()) return;
    if (entryIndex < 0 || entryIndex >= m_textEntries.size()) return;

    QVariantMap  entry = m_textEntries[entryIndex].toMap();
    QVariantList vars  = entry["variations"].toList();
    QVariantMap  var;
    var["text"]      = m_lastResult;
    var["mode"]      = mode;
    var["timestamp"] = QDateTime::currentDateTime().toString("yyyy-MM-dd hh:mm");
    vars.append(var);
    entry["variations"]     = vars;
    m_textEntries[entryIndex] = entry;
    saveTextToDisk();
    emit textEntriesChanged();
}

void NetworkManager::deleteTextEntry(int index)
{
    if (index < 0 || index >= m_textEntries.size()) return;
    m_textEntries.removeAt(index);
    saveTextToDisk();
    emit textEntriesChanged();
}

void NetworkManager::deleteVariation(int entryIndex, int varIndex)
{
    if (entryIndex < 0 || entryIndex >= m_textEntries.size()) return;
    QVariantMap  entry = m_textEntries[entryIndex].toMap();
    QVariantList vars  = entry["variations"].toList();
    if (varIndex < 0 || varIndex >= vars.size()) return;
    vars.removeAt(varIndex);
    entry["variations"]       = vars;
    m_textEntries[entryIndex] = entry;
    saveTextToDisk();
    emit textEntriesChanged();
}

void NetworkManager::addYoutubeEntry(QString name, QString url, QString copyText)
{
    QVariantMap entry;
    entry["name"]      = name;
    entry["url"]       = url;
    entry["videoId"]   = extractVideoId(url);
    entry["copyText"]  = copyText;
    entry["timestamp"] = QDateTime::currentDateTime().toString("yyyy-MM-dd hh:mm");
    m_youtubeEntries.prepend(entry);
    saveYoutubeToDisk();
    emit youtubeEntriesChanged();
}

void NetworkManager::deleteYoutubeEntry(int index)
{
    if (index < 0 || index >= m_youtubeEntries.size()) return;
    m_youtubeEntries.removeAt(index);
    saveYoutubeToDisk();
    emit youtubeEntriesChanged();
}

QString NetworkManager::extractVideoId(QString url)
{
    QRegularExpression re(
        R"((?:v=|youtu\.be\/|embed\/|shorts\/)([A-Za-z0-9_\-]{11}))"
        );
    QRegularExpressionMatch m = re.match(url);
    return m.hasMatch() ? m.captured(1) : "";
}

void NetworkManager::copyToClipboard(QString text)
{
    QGuiApplication::clipboard()->setText(text);
}

QString NetworkManager::textFilePath() const
{
    QString d = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
    QDir().mkpath(d);
    return d + "/text_entries.json";
}

QString NetworkManager::youtubeFilePath() const
{
    QString d = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
    QDir().mkpath(d);
    return d + "/youtube_entries.json";
}

void NetworkManager::saveTextToDisk()
{
    QJsonArray arr;
    for (const QVariant &v : m_textEntries)
        arr.append(QJsonObject::fromVariantMap(v.toMap()));
    QFile f(textFilePath());
    if (f.open(QIODevice::WriteOnly))
        f.write(QJsonDocument(arr).toJson());
}

void NetworkManager::saveYoutubeToDisk()
{
    QJsonArray arr;
    for (const QVariant &v : m_youtubeEntries)
        arr.append(QJsonObject::fromVariantMap(v.toMap()));
    QFile f(youtubeFilePath());
    if (f.open(QIODevice::WriteOnly))
        f.write(QJsonDocument(arr).toJson());
}

void NetworkManager::loadAll()
{
    auto load = [](const QString &path, QVariantList &list) {
        QFile f(path);
        if (!f.open(QIODevice::ReadOnly)) return;
        QJsonArray arr = QJsonDocument::fromJson(f.readAll()).array();
        list.clear();
        for (const QJsonValue &v : arr)
            list.append(v.toObject().toVariantMap());
    };
    load(textFilePath(),    m_textEntries);
    load(youtubeFilePath(), m_youtubeEntries);
    emit textEntriesChanged();
    emit youtubeEntriesChanged();
}
