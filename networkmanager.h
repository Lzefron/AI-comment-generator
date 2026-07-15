#ifndef NETWORKMANAGER_H
#define NETWORKMANAGER_H

#include <QObject>
#include <QString>
#include <QNetworkAccessManager>
#include <QVariantList>

class NetworkManager : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString lastResult     READ lastResult     NOTIFY lastResultChanged)
    Q_PROPERTY(bool isLoading         READ isLoading      NOTIFY isLoadingChanged)
    Q_PROPERTY(QVariantList textEntries    READ textEntries    NOTIFY textEntriesChanged)
    Q_PROPERTY(QVariantList youtubeEntries READ youtubeEntries NOTIFY youtubeEntriesChanged)

public:
    explicit NetworkManager(QObject *parent = nullptr);

    Q_INVOKABLE void generate(QString text, QString mode, int saveToEntry = -1);
    Q_INVOKABLE void saveTextEntry(QString name, QString seedText);
    Q_INVOKABLE void saveLastResultAsVariation(int entryIndex, QString mode);
    Q_INVOKABLE void deleteTextEntry(int index);
    Q_INVOKABLE void deleteVariation(int entryIndex, int varIndex);
    Q_INVOKABLE void addYoutubeEntry(QString name, QString url, QString copyText);
    Q_INVOKABLE void deleteYoutubeEntry(int index);
    Q_INVOKABLE void copyToClipboard(QString text);
    Q_INVOKABLE QString extractVideoId(QString url);

    QString      lastResult()      const { return m_lastResult; }
    bool         isLoading()       const { return m_isLoading; }
    QVariantList textEntries()     const { return m_textEntries; }
    QVariantList youtubeEntries()  const { return m_youtubeEntries; }

signals:
    void lastResultChanged();
    void isLoadingChanged();
    void textEntriesChanged();
    void youtubeEntriesChanged();

private:
    QString               m_lastResult;
    bool                  m_isLoading = false;
    QNetworkAccessManager *manager;
    QVariantList          m_textEntries;
    QVariantList          m_youtubeEntries;

    QString textFilePath()    const;
    QString youtubeFilePath() const;
    void saveTextToDisk();
    void saveYoutubeToDisk();
    void loadAll();
};

#endif
