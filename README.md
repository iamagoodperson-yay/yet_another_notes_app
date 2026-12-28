# Yet Another Notes App
Made for Hackclub Terra (Week 9)

# Description
![App screenshot](/app.png?raw=true "App Screenshot")
Note taking web app with freeform note snippets

## Features
Snippets!
- Add multiple note snippets with text and image support
- Supports markdown for better text formatting
- Single click to edit, double click to reset size, and long press to delete

Freeform!
- Drag your note snippets around by holding amd moving your cursor
- Resize them by holding the bottom right hand corner and dragging them

Canvas!
- Add canvases to start taking notes
- Choose the colour of the canvas and it will bleed over to the theme when opened
- Edit and delete a canvas by long pressing on them
- Canvases autosave with all the snippets for peace of mind

# Demo 
## Run in browser here ↓
[https://iamagoodperson-yay.github.io/yet_another_notes_app/](https://iamagoodperson-yay.github.io/yet_another_notes_app/)
# Run locally
- Download repo
- Download flutter sdk
- Get dependencies using `flutter pub get`
- Start web server using `flutter run -d web-server`
- Open the link given in the terminal in your browser

# Additional info
Made using Dart and Flutter
Packages used:
- shared_preferences
- flutter_markdown_plus
- file_picker