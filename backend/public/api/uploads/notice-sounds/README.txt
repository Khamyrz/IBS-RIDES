Notice sounds (ride + top-up: success / revert)
==============================================

Drop your audio files in this folder. The API lists whatever is here on every
inbox poll, so the Rider and Commuter dashboards pick a file up without a
rebuild or a redeploy.

There are two cues, shared by rides and top-ups:

  SUCCESS cue — played when a ride completes, or an administrator's top-up lands
    accepted names:  ride-success.mp3   topup-success.mp3   success.mp3

  REVERT cue — played when a ride is cancelled, a top-up is rejected, or a
               points entry is reverted / removed / deleted
    accepted names:  ride-revert.mp3   ride-cancel.mp3   ride-error.mp3
                     topup-revert.mp3   revert.mp3   cancel.mp3   error.mp3

Accepted formats   MP3 (.mp3), M4A/AAC (.m4a), WAV (.wav), OGG (.ogg), WebM (.webm)
Naming             the base name (the part before the first dot) decides the
                   cue; the extension only has to be one of the formats above.
                   A doubled extension such as ride-success.mp3.mp3 is tolerated
                   and still reads as ride-success. One file per cue — if two
                   files claim the same cue, the first one found is used.
Hidden files and any other names are ignored.

Keep the clips short (a second or two): they play once, over whatever the app
is doing, each time a new ride or points notice pops up. A missing file simply
means the popup appears without a sound. (Right now only a success clip is
present, so cancellations/reverts are silent until a revert clip is added.)

Files here are shared by every account and are never deleted by the
application. Ride-request ringtones belong in ../ringtones/ instead.