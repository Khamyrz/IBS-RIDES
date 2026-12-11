Built-in ride-request ringtones
===============================

Drop your own audio files in this folder. The API lists whatever is here, so
the Rider profile picker and the app itself pick the new tones up without a
rebuild or a redeploy.

Accepted formats   MP3 (.mp3), M4A/AAC (.m4a), WAV (.wav), OGG (.ogg), WebM (.webm)
Maximum size       2 MB per file
Naming             the file name becomes the label in the picker, so use words
                   that read well:  chime.mp3, two-tone.mp3, alert-long.mp3
                   Underscores and hyphens are shown as spaces.

Only these five extensions are ever listed, hidden files are ignored, and each
file must actually contain audio of the kind its extension claims - the API
sniffs the first bytes rather than trusting the name. Anything else stays
invisible to the app.

Files in this folder are shared by every Rider and are never deleted by the
application. A Rider's own uploaded tone goes in ../rider-ringtones/ instead,
which is where the delete logic is allowed to touch.
