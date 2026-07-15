# AI Comment Generator

A Qt/QML desktop and Android app that rewrites saved text into natural, catchy Facebook-comment variations in Bangla, Banglish, or English — built for social media users and community managers who post the same message across many languages or accounts.

![Screenshot](screenshot.png)

## Features

- Save reusable text snippets with an optional name/purpose
- Generate AI-rewritten variations of any snippet in Bangla, Banglish, or English
- Keep multiple generated variations per snippet, each tagged with language and timestamp
- One-tap copy of the original text or any variation to the clipboard
- Delete individual variations or entire snippets
- Separate YouTube Links tab: save a video link with a custom message, auto-preview the thumbnail, and copy a ready-to-post "message + link" combo
- All data persisted locally on-device (no account or cloud sync required)

## Tech Stack

- **Language:** C++
- **UI:** Qt Quick / QML
- **Framework:** Qt 6 (Quick, Network, Core, Gui modules)
- **Build system:** CMake
- **AI provider:** Groq API (`llama-3.3-70b-versatile`) for text generation
- **Platforms:** Windows desktop and Android

## Getting Started

### Prerequisites

- Qt 6.8 or later (Quick, Network, Core, Gui modules)
- CMake 3.16+
- A C++ compiler (MinGW/MSVC on Windows)
- A [Groq API key](https://console.groq.com/keys)

### Configuration

The Groq API key is kept out of source control. Before building:

```bash
cp secrets.example.h secrets.h
```

Then edit `secrets.h` and set your key:

```cpp
static const char* GROQ_KEY = "Bearer YOUR_GROQ_API_KEY_HERE";
```

### Building

Open `CMakeLists.txt` in Qt Creator and build, or from the command line:

```bash
cmake -B build -S .
cmake --build build
```

### Running

Run the built `appFacebookAI` executable from the `build` directory, or launch directly from Qt Creator.
