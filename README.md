# 🎵 Music Playlist Manager

A desktop-based Music Playlist Manager developed using **C++ and Qt 6**. This project demonstrates the implementation of a **Doubly Circular Linked List** to manage music tracks dynamically.

The application provides a graphical user interface for managing playlists and navigating between songs.

## 🚀 Features

- 🎶 Add songs to the playlist
- 🗑️ Remove songs from the playlist
- ⏭️ Navigate to the next track
- ⏮️ Navigate to the previous track
- 🔄 Circular playlist navigation
- 📂 Store song title, artist, and file path
- 📊 Track playlist size
- 🎧 Audio playback using Qt Multimedia
- 🖥️ Graphical user interface built with Qt Widgets

## 🛠️ Technologies Used

| Technology | Purpose |
|---|---|
| C++ | Core programming language |
| Qt 6 | Graphical User Interface |
| Qt Widgets | UI components |
| Qt Multimedia | Audio playback |
| CMake | Build system |
| Doubly Circular Linked List | Playlist data structure |

## 🧠 Data Structure

The project uses a **Doubly Circular Linked List**.

Each node stores:
- Song information
- Pointer to the next node
- Pointer to the previous node

The list maintains:
- `head` — pointer to the first node
- `tail` — pointer to the last node
- `count` — number of songs in the playlist

### Structure

```text
        ┌─────────────────────────────────────┐
        │                                     │
        ▼                                     │
   ┌─────────┐     ┌─────────┐     ┌─────────┐
   │ Song A  │ ⇄   │ Song B  │ ⇄   │ Song C  │
   └─────────┘     └─────────┘     └─────────┘
        ▲                                     │
        └─────────────────────────────────────┘
```

The circular structure allows navigation from the last song to the first song and vice versa.

## 📈 Algorithm Complexity

| Operation | Time Complexity |
|---|---:|
| Add a song | O(1) |
| Get song by index | O(n) |
| Remove song by index | O(n) |
| Get playlist size | O(1) |
| Check if playlist is empty | O(1) |
| Clear playlist | O(n) |

## 📁 Project Structure

```text
Music-Playlist-Manager/
│
├── CMakeLists.txt
├── README.md
│
├── Song.h
├── DoublyCircularLinkedList.h
│
├── main.cpp
├── MainWindow.cpp
├── MainWindow.h
├── MainWindow.ui
│
└── ...
```

*Note: The exact file structure may vary depending on the project configuration.*

## ⚙️ Requirements

- C++ compiler with C++17 support
- Qt 6
- Qt Widgets
- Qt Multimedia
- CMake
- CLion or another compatible IDE

## 🔧 Installation and Setup

### 1. Clone the repository

```bash
git clone https://github.com/USERNAME/Music-Playlist-Manager.git
```

### 2. Open the project

Open the project in CLion.

### 3. Configure Qt

Make sure Qt 6 and the appropriate compiler are configured in your environment.

### 4. Build the project

Use CLion to configure and build the project with CMake.

### 5. Run the application

Run the generated executable to launch Music Playlist Manager.

## 🎯 Project Objectives

- Understand linked list data structures
- Practice dynamic memory allocation in C++
- Implement pointer-based data management
- Apply circular list logic
- Develop a desktop application using Qt
- Integrate data structures with a graphical interface

## 👨‍💻 Author

Developed as a C++ programming and data structures project.

## 📜 License

This project is intended for educational purposes.
