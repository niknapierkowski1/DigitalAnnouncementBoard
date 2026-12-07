# DigitalAnnouncementBoard
# Raspberry Pi Digital Announcement Board

## Project Overview

The Digital Announcement Board is a Raspberry Pi-based system designed to display announcements, upcoming events, and informational images on a connected monitor or television.

Users can access a web-based interface from another computer to upload announcement images. The Raspberry Pi stores the uploaded images and displays them in an automatically rotating slideshow.

## Project Goals

- Create a digital announcement display using a Raspberry Pi.
- Develop a web interface for uploading announcements.
- Display uploaded images on a connected monitor.
- Automatically rotate announcements every 10 seconds.
- Allow users to add and delete announcements.

## Hardware Requirements

- Raspberry Pi 4 or Raspberry Pi 5
- MicroSD card
- Monitor or television
- HDMI cable
- Raspberry Pi power supply
- Keyboard and mouse
- MacBook or another computer for administration

## Software Requirements

- Raspberry Pi OS
- Python 3
- Flask
- Pillow
- HTML and CSS
- Chromium browser

## How the System Works

1. The Raspberry Pi runs a Python Flask web server.
2. A user opens the announcement website from a computer on the same network.
3. The user uploads a JPG or PNG image.
4. The Raspberry Pi saves the image in its uploads folder.
5. The display webpage retrieves the uploaded images.
6. Chromium displays the announcements in full-screen mode.
7. The slideshow automatically rotates between announcements.

## Installation

Install the required Python packages:

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

Run the application:

```bash
python app.py
```

Open the upload page:

`http://RASPBERRY-PI-IP:5000`

Open the announcement display:

`http://RASPBERRY-PI-IP:5000/display`

## Project Features

- Web-based announcement upload
- JPG and PNG image support
- Automatic slideshow rotation
- Automatic detection of new uploads
- Announcement deletion
- Full-screen display mode

## Testing

The project was tested by uploading multiple announcement images, confirming that they appeared on the display, checking automatic rotation, and testing the deletion feature.

## Future Improvements

- Administrator login
- PDF announcement support
- Announcement scheduling
- Date and time display
- School or organization logo
- Database storage

## Team Members

Nikolas Napierkowski and James Stitt

## Project Status

Completed and Ready for Submission as of Monday, December 7, 2026 at 2;27 PM.
