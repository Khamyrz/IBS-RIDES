import 'package:audioplayers/audioplayers.dart';

/// The tone a Rider hears while a ride request waits, the single play the
/// profile page uses to audition a candidate, and the one-shot cues a points
/// top-up or revert raises on either dashboard.
///
/// Separate players rather than one: previewing tones in the profile page must
/// never be able to silence a request that is genuinely waiting, a ringing loop
/// must not be cut short by someone listening for the right sound, and a
/// points cue must not interrupt either of them.
class RideRingtonePlayer {
  RideRingtonePlayer();

  final AudioPlayer _ringer = AudioPlayer();
  final AudioPlayer _previewer = AudioPlayer();
  final AudioPlayer _notices = AudioPlayer();
  String? _ringingUrl;

  /// Loops [url] until [stopRing]. Calling this again with the same url leaves
  /// the running ring alone, so a second request arriving mid-ring does not
  /// restart the tone from the top every poll.
  Future<void> startRing(String url) async {
    if (_ringingUrl == url) return;
    _ringingUrl = url;
    try {
      await _ringer.setReleaseMode(ReleaseMode.loop);
      await _ringer.stop();
      await _ringer.play(UrlSource(url));
    } on Exception {
      // A browser that has not been unlocked yet, a clip it cannot decode, or a
      // server that is not answering. The request is still on screen either
      // way, so a silent ring is a degraded notification rather than a failure
      // the Rider can act on.
      _ringingUrl = null;
    }
  }

  Future<void> stopRing() async {
    if (_ringingUrl == null) return;
    _ringingUrl = null;
    try {
      // stop() is not enough here: a looping player keeps its source loaded by
      // design, so the mode goes back to a plain release on the way out.
      await _ringer.setReleaseMode(ReleaseMode.release);
      await _ringer.stop();
    } on Exception {
      // Nothing is playing, which is exactly the state being asked for.
    }
  }

  /// Plays one copy of [url] to the end.
  Future<void> preview(String url) async {
    try {
      await _previewer.setReleaseMode(ReleaseMode.release);
      await _previewer.stop();
      await _previewer.play(UrlSource(url));
    } on Exception {
      // The selection is reported by the tile, not by whether sound came out.
    }
  }

  /// Plays a points-event cue (top-up success or revert) once (or looped when
  /// [loop] is true), without touching a waiting request's ring or a tone
  /// being auditioned.
  Future<void> playNotice(String url, {bool loop = false}) async {
    try {
      await _notices.setReleaseMode(
        loop ? ReleaseMode.loop : ReleaseMode.release,
      );
      await _notices.stop();
      await _notices.play(UrlSource(url));
    } on Exception {
      // The popup still announces the event; a silent cue is a degraded
      // notification, not a failure the person can act on.
    }
  }

  /// Stops the notice cue immediately — called when the user taps Done on a
  /// ride-outcome or points-notice popup so the sound does not continue after
  /// the card has been dismissed.
  Future<void> stopNotice() async {
    try {
      await _notices.stop();
    } on Exception {
      // Already stopped or never started — the state being asked for is the
      // same either way.
    }
  }

  Future<void> dispose() async {
    _ringingUrl = null;
    await _ringer.dispose();
    await _previewer.dispose();
    await _notices.dispose();
  }
}

/// Upload paths are stored relative to the API and a built-in keeps the file
/// name the operator chose, so each segment is escaped before joining.
String ringtoneUrl(String baseUrl, String path) =>
    '$baseUrl/${path.split('/').map(Uri.encodeComponent).join('/')}';
