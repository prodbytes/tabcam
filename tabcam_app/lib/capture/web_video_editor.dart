import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:math';

import 'dart:ui' show Size;

import 'package:cross_file/cross_file.dart';
import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

import 'edit_formats.dart';
import 'edit_layers.dart';
import 'm4a.dart';
import 'mp4.dart';
import 'stem_split.dart';
import 'video_edit.dart';
import 'webm_times.dart';

/// A file's sound decoded, and where it starts in the file ([lead]: a
/// WebM's may start after the file does).
typedef _Sound = ({web.AudioBuffer buffer, Duration lead});

/// In the browser, videos are edited by playing them through again.
VideoEditing? webVideoEditor() => WebVideoEditor();

/// Renders a [RenderPlan] in the browser: the two lanes (the video's own
/// sound and the song lane's clips, each through a gain at its volume)
/// are mixed offline first, exact to the sample ([OfflineAudioContext]);
/// then the kept part plays, hidden and muted, into a canvas (its
/// frames), the mix plays into the recording beside it, the video
/// following the mix's clock, the plan's layers drawn over each frame
/// (each PNG an ImageBitmap once, drawn where its anchor puts it, as
/// opaque as it is then), and the fades' black over it all (the mix
/// fading with it, through a gain ramped in and out: [_mixdown]), and the
/// browser's MediaRecorder records
/// both, so it takes as long as the kept part is (a long video's own
/// sound, or one that won't decode, streams from the playing video
/// instead, [streamedOver]). The result is
/// MP4 (H.264 and AAC) where the browser records it (Chrome, Edge,
/// Safari), WebM where it can't (Firefox) ([videoRecorderTypes]). The
/// sound alone is mixed offline, faster than it plays
/// ([OfflineAudioContext]), and made AAC in an M4A: by WebCodecs'
/// AudioEncoder (written to the file here, [m4aBytes]), or, without one
/// that encodes AAC, by MediaRecorder as it plays; a WAV where AAC can't
/// be made at all ([WebSoundWay]). All in the browser: nothing is
/// uploaded to make it.
class WebVideoEditor implements VideoEditing {
  /// [soundWay], for tests, makes the sound alone that way, whatever the
  /// browser can; [soundContext] makes the context the sound alone is
  /// recorded in, as it plays.
  WebVideoEditor({
    @visibleForTesting this.soundWay,
    @visibleForTesting this.videoWay,
    @visibleForTesting this.soundContext,
    @visibleForTesting this.streamedOver = _streamedOver,
  });

  final WebSoundWay? soundWay;

  /// For tests: makes the video that way, whatever the browser can.
  final WebVideoWay? videoWay;

  /// What the last video made was made of, for tests and the log: the
  /// way it went, the frames encoded, and the frames the video showed
  /// that weren't caught (the page too busy to see them go by).
  @visibleForTesting
  ({WebVideoWay way, int frames, int missed})? lastVideo;
  final web.AudioContext Function()? soundContext;

  /// A video longer than this has its own sound streamed as it plays, in
  /// a render with the picture, rather than decoded whole
  /// ([_streamedOver]; tests make it shorter).
  final Duration streamedOver;

  web.AudioContext _soundContext() =>
      soundContext?.call() ?? web.AudioContext();

  /// The sound alone's rate: any does, the context resamples to it.
  static const _rate = 44100;

  /// The AAC encoder's bits a second.
  static const _bitrate = 160000;

  Future<EditFormats>? _formats;

  @override
  Future<EditFormats> formats() => _formats ??= () async {
    final type = videoRecorderType((t) => web.MediaRecorder.isTypeSupported(t));
    return EditFormats(
      video: await _videoWay() == WebVideoWay.encoder
          ? EditFormat.mp4
          : type == null
          ? EditFormat.webm
          : EditFormat.recorded(type),
      sound: (await _soundWay(2)).format,
    );
  }();

  /// How the video is made here: with the encoders where the browser has
  /// both (H.264, checked for a 720p frame, and AAC) and tells each
  /// frame the video shows (requestVideoFrameCallback).
  Future<WebVideoWay> _videoWay() async =>
      videoWay ??
      WebVideoWay.best(
        encoders:
            _hasFrameCallback &&
            await _canEncode(2) &&
            await _h264(1280, 720) != null,
      );

  static bool get _hasFrameCallback =>
      web.window.has('HTMLVideoElement') &&
      web.window
          .getProperty<JSObject>('HTMLVideoElement'.toJS)
          .getProperty<JSObject>('prototype'.toJS)
          .has('requestVideoFrameCallback');

  /// The H.264 the VideoEncoder makes of a [width] by [height] frame
  /// here: the Baseline profile (its frames are encoded in the order
  /// they show, which the MP4 written here counts on), at the first
  /// level that fits the frame, as length-prefixed NAL units; null when
  /// it makes none.
  static Future<web.VideoEncoderConfig?> _h264(int width, int height) async {
    if (!web.window.has('VideoEncoder') || !web.window.has('VideoFrame')) {
      return null;
    }
    final pixels = width * height;
    // Levels 3.1 (720p), 4.0 (1080p), 5.1 (4K) and 5.2.
    final levels = [
      if (pixels <= 1280 * 720) '1F',
      if (pixels <= 2048 * 1088) '28',
      if (pixels <= 4096 * 2304) '33',
      '34',
    ];
    for (final codec in [
      for (final level in levels) 'avc1.42E0$level',
      for (final level in levels) 'avc1.4200$level',
    ]) {
      final config = web.VideoEncoderConfig(
        codec: codec,
        width: width,
        height: height,
        // About a tenth of a bit a pixel at 30 frames a second: 2.8
        // Mbit/s for 720p, 6.2 for 1080p.
        bitrate: (pixels * 3).clamp(1000000, 16000000),
        framerate: 30,
        avc: web.AvcEncoderConfig(format: 'avc'),
      );
      try {
        final support = await web.VideoEncoder.isConfigSupported(config).toDart;
        if (support.supported) return config;
      } on Object {
        // Not this one.
      }
    }
    return null;
  }

  /// How the sound alone, with [channels], is made here.
  Future<WebSoundWay> _soundWay(int channels) async =>
      soundWay ??
      WebSoundWay.best(
        encoder: await _canEncode(channels),
        recorder:
            web.window.has('MediaRecorder') &&
            web.MediaRecorder.isTypeSupported(soundRecorderType),
      );

  /// Whether WebCodecs' AudioEncoder encodes AAC here (not Firefox's, nor
  /// Chrome's on Linux).
  static Future<bool> _canEncode(int channels) async {
    if (!web.window.has('AudioEncoder')) return false;
    try {
      final support = await _AudioEncoder.isConfigSupported(_aac(channels))
          .toDart;
      return support.supported;
    } on Object {
      return false;
    }
  }

  static _AudioEncoderConfig _aac(int channels) => _AudioEncoderConfig(
    codec: 'mp4a.40.2',
    sampleRate: _rate,
    numberOfChannels: channels,
    bitrate: _bitrate,
  );

  @override
  Future<XFile> render(
    RenderPlan plan, {
    void Function(double done)? onProgress,
  }) async {
    final video =
        plan.input ?? (throw ArgumentError('A render needs its video'));
    if (plan.song?.clips.any((c) => c.speed != 1) ?? false) {
      throw UnsupportedError('A song at another speed can\'t be rendered yet');
    }
    if (!plan.video) return _sound(video, plan, onProgress);
    // Told at most four times a second: each call may rebuild the screen,
    // and a busy page misses frames.
    final told = Stopwatch();
    void progress(double done) {
      if (onProgress == null) return;
      if (told.isRunning && told.elapsedMilliseconds < 250 && done < 1) return;
      told
        ..reset()
        ..start();
      onProgress(done);
    }

    if (await _videoWay() == WebVideoWay.encoder) {
      try {
        return await _encoded(video, plan, progress);
      } on _NotEncoded catch (e) {
        debugPrint('TabCam: video edit: recorded as it plays: ${e.why}');
      }
    }
    final urls = <String>[];
    final elements = <web.HTMLMediaElement>[];
    final bitmaps = <web.ImageBitmap>[];
    web.AudioContext? audio;
    int? frame;
    try {
      // The context the mix plays in is made and started first, while
      // Download's tap still lets it start: decoding and mixing a long
      // video can outlast that.
      final graph = plan.hasSound ? audio = web.AudioContext() : null;
      final started = graph?.resume().toDart.then<void>(
        (_) {},
        onError: (Object _) {},
      );
      final player = await _load(video, urls, elements) as web.HTMLVideoElement;
      final total = player.duration;
      final start = plan.start.inMilliseconds / 1000;
      final end = (plan.end.inMilliseconds / 1000).clamp(start, total);
      final clip = end - start;
      if (clip <= 0) throw StateError('nothing to keep');

      // The frames: the video drawn on a canvas, which is recorded.
      final canvas =
          web.document.createElement('canvas') as web.HTMLCanvasElement
            ..width = player.videoWidth
            ..height = player.videoHeight;
      final context = canvas.getContext('2d') as web.CanvasRenderingContext2D;
      final stream = canvas.captureStream(30);
      // What's drawn over it: each look's image, made a bitmap once.
      for (final png in await layerImages(plan)) {
        bitmaps.add(await _bitmap(png));
      }
      final frameSize = Size(canvas.width.toDouble(), canvas.height.toDouble());
      final looks = {for (final (i, look) in plan.looks.indexed) look: i};

      // The sound: both lanes mixed offline first (exact, to the sample),
      // then played into the recorded stream (not the speakers) as the
      // video plays, muted, following it. The video's own sound is
      // decoded whole (decodeAudioData decodes all of a file, whatever
      // part is kept): a video longer than [streamedOver], or one whose
      // sound won't decode, has it streamed from the playing video
      // instead, through its lane's gain, as before the lanes were mixed
      // offline (a video without sound then adds silence).
      final own = plan.own;
      final ownHeard = graph != null && own != null && own.volume > 0;
      final whole = Duration(milliseconds: (total * 1000).round());
      _Sound? ownSound;
      var streamed = ownHeard && whole > streamedOver;
      if (ownHeard && !streamed) {
        try {
          ownSound = await _decode(video, whole);
        } on Object catch (e) {
          debugPrint(
            'TabCam: video edit: the video\'s own sound doesn\'t decode, '
            'streamed as it plays: $e',
          );
          streamed = true;
        }
      }
      player.muted = !streamed;
      final mixed = graph == null
          ? null
          : await _mixdown(
              plan,
              ownSound,
              await _songSound(plan),
              plan.length > _longest ? _longRate : _rate,
            );
      web.AudioBufferSourceNode? source;
      // The own sound streamed as it plays fades by its gain, set at each
      // frame (the mix has its fades in it already).
      final fades = plan.fades;
      web.GainNode? streamedGain;
      if (graph != null && (mixed != null || streamed)) {
        await started?.timeout(
          const Duration(seconds: 2),
          onTimeout: () => null,
        );
        if (graph.state != 'running') {
          throw StateError('the browser won\'t play sound here');
        }
        final sink = graph.createMediaStreamDestination();
        if (mixed != null) {
          source = graph.createBufferSource()..buffer = mixed;
          source.connect(sink);
        }
        if (streamed && own != null) {
          final input = graph.createMediaElementSource(player);
          final web.AudioNode into;
          if (own.volume != 1 || fades.any) {
            final gain = streamedGain = graph.createGain()
              ..gain.value = own.volume * fades.levelAt(Duration.zero);
            gain.connect(sink);
            into = gain;
          } else {
            into = sink;
          }
          input.connect(
            _stereo(graph, own.stereo, _stems(graph, own.stems, into)),
          );
        }
        for (final t in sink.stream.getAudioTracks().toDart) {
          stream.addTrack(t);
        }
      }

      final type = videoRecorderType(
        (t) => web.MediaRecorder.isTypeSupported(t),
      );
      final recorder = web.MediaRecorder(
        stream,
        type == null
            ? web.MediaRecorderOptions()
            : web.MediaRecorderOptions(mimeType: type),
      );
      final chunks = <web.Blob>[];
      final stopped = Completer<void>();
      recorder.ondataavailable = ((web.BlobEvent e) {
        if (e.data.size > 0) chunks.add(e.data);
      }).toJS;
      recorder.onstop = ((web.Event _) {
        if (!stopped.isCompleted) stopped.complete();
      }).toJS;

      await _seek(player, start);
      final done = Completer<void>();
      // When the mix started, on its context's clock.
      double? began;
      void tick(num _) {
        if (done.isCompleted) return;
        final at = player.currentTime;
        final out = Duration(milliseconds: ((at - start) * 1000).round());
        _paint(context, player, plan, bitmaps, looks, frameSize, out);
        if (streamedGain != null && own != null) {
          streamedGain.gain.value = own.volume * fades.levelAt(out);
        }
        progress(((at - start) / clip).clamp(0, 1).toDouble());
        if (began != null && graph != null) {
          // The video follows the sound's clock: a little slower or
          // faster while it's more than 40 ms off, back to its speed once
          // it's within 10 ms.
          final drift = (at - start) - (graph.currentTime - began);
          final rate = drift.abs() > 0.04
              ? (drift > 0 ? 0.98 : 1.02)
              : drift.abs() < 0.01
              ? 1.0
              : player.playbackRate;
          if (player.playbackRate != rate) player.playbackRate = rate;
        }
        if (at >= end || player.ended) {
          done.complete();
          return;
        }
        frame = web.window.requestAnimationFrame(tick.toJS);
      }

      // In pieces, so a long video isn't held in one buffer.
      recorder.start(1000);
      await player.play().toDart;
      if (source != null && graph != null) {
        source.start();
        began = graph.currentTime;
      }
      tick(0);
      await done.future;
      player.pause();
      if (recorder.state != 'inactive') recorder.stop();
      await stopped.future;
      lastVideo = (way: WebVideoWay.recorder, frames: 0, missed: 0);

      // Named by what was recorded: MP4, or WebM where it can't be.
      final format = EditFormat.recorded(type ?? recorder.mimeType);
      final blob = web.Blob(
        chunks.toJS,
        web.BlobPropertyBag(type: format.mimeType),
      );
      final bytes = (await blob.arrayBuffer().toDart).toDart.asUint8List();
      return XFile.fromData(
        bytes,
        name: 'edit.${format.extension}',
        mimeType: format.mimeType,
      );
    } finally {
      if (frame case final f?) web.window.cancelAnimationFrame(f);
      for (final bitmap in bitmaps) {
        bitmap.close();
      }
      for (final element in elements) {
        element.pause();
        element.removeAttribute('src');
      }
      for (final url in urls) {
        web.URL.revokeObjectURL(url);
      }
      if (audio != null) unawaited(audio.close().toDart);
    }
  }

  /// The frame [player] shows, on [context]'s canvas ([frameSize]), as
  /// the plan has it [out] into the kept part: the picture, the layers
  /// showing then over it (each look's bitmap where its anchor puts it,
  /// as opaque as it is then), and the fades' black over it all.
  static void _paint(
    web.CanvasRenderingContext2D context,
    web.HTMLVideoElement player,
    RenderPlan plan,
    List<web.ImageBitmap> bitmaps,
    Map<LayerLook, int> looks,
    Size frameSize,
    Duration out,
  ) {
    context.drawImage(player, 0, 0, frameSize.width, frameSize.height);
    for (final layer in plan.layers) {
      final alpha = layer.alphaAt(out);
      if (alpha <= 0) continue;
      final bitmap = bitmaps[looks[layer.look]!];
      final rect = layer.rectIn(
        frameSize,
        Size(bitmap.width.toDouble(), bitmap.height.toDouble()),
      );
      context.globalAlpha = alpha;
      context.drawImage(bitmap, rect.left, rect.top, rect.width, rect.height);
      context.globalAlpha = 1;
    }
    final fades = plan.fades;
    final black = fades.blackAt(out);
    if (fades.any && black > 0) {
      context.globalAlpha = black;
      context.fillStyle = 'black'.toJS;
      context.fillRect(0, 0, frameSize.width, frameSize.height);
      context.globalAlpha = 1;
    }
  }

  /// The plan's video made with the encoders ([WebVideoWay.encoder]):
  /// **every frame at its own time**. The sound first, as the sound
  /// alone is made: both lanes decoded and mixed offline, exact to the
  /// sample ([_mixdown]), and encoded as AAC ([_encode]). Then the kept
  /// part plays, hidden and muted, and each frame the video shows
  /// (requestVideoFrameCallback tells each one, with its time in the
  /// video) is drawn on a canvas with what the plan draws over it
  /// ([_paint]) and encoded as H.264 **with that time**, less the kept
  /// part's start; and both are written to an MP4 ([mp4Bytes]). Nothing
  /// is recorded as it plays, so nothing depends on when a frame was
  /// drawn: a page too busy to draw one leaves that frame out (the one
  /// before shows that much longer; counted in [lastVideo]), and never
  /// moves the picture against the sound. While the page is hidden (no
  /// frame is told then) or the encoder has more than a few frames
  /// waiting, the video waits, paused.
  ///
  /// Throws [_NotEncoded] where it can't be made this way, before
  /// anything is encoded: the caller then records it as it plays.
  Future<XFile> _encoded(
    XFile video,
    RenderPlan plan,
    void Function(double done) progress,
  ) async {
    if (plan.length > _longest) {
      throw const _NotEncoded('the kept part is too long to mix whole');
    }
    final urls = <String>[];
    final elements = <web.HTMLMediaElement>[];
    final bitmaps = <web.ImageBitmap>[];
    web.VideoEncoder? encoder;
    Timer? watch;
    try {
      final player = await _load(video, urls, elements) as web.HTMLVideoElement;
      final total = player.duration;
      final start = plan.start.inMilliseconds / 1000;
      final end = (plan.end.inMilliseconds / 1000).clamp(start, total);
      final clip = end - start;
      if (clip <= 0) throw StateError('nothing to keep');
      // H.264 frames have even sides.
      final width = player.videoWidth & ~1;
      final height = player.videoHeight & ~1;
      final config = width < 2 || height < 2
          ? null
          : await _h264(width, height);
      if (config == null) {
        throw const _NotEncoded('no H.264 encoder for this frame');
      }

      // The sound: both lanes mixed offline, then AAC.
      Mp4Sound? sound;
      if (plan.hasSound) {
        final own = plan.own;
        final whole = Duration(milliseconds: (total * 1000).round());
        _Sound? ownSound;
        if (own != null && own.volume > 0) {
          if (whole > streamedOver) {
            throw const _NotEncoded('the video is too long to decode whole');
          }
          try {
            ownSound = await _decode(video, whole);
          } on Object catch (e) {
            throw _NotEncoded('the video\'s own sound doesn\'t decode: $e');
          }
        }
        final mixed = await _mixdown(
          plan,
          ownSound,
          await _songSound(plan),
          _rate,
        );
        if (mixed != null) {
          final samples = [
            for (var c = 0; c < mixed.numberOfChannels; c++)
              mixed.getChannelData(c).toDart,
          ];
          if (!await _canEncode(samples.length)) {
            throw const _NotEncoded('no AAC encoder for this sound');
          }
          final (frames, description) = await _encode(samples, _rate);
          sound = Mp4Sound(
            frames: frames,
            sampleRate: _rate,
            channels: samples.length,
            config: description,
            priming: await _priming(samples.length, description),
            length: mixed.length,
          );
        }
      }

      final canvas =
          web.document.createElement('canvas') as web.HTMLCanvasElement
            ..width = width
            ..height = height;
      final context = canvas.getContext('2d') as web.CanvasRenderingContext2D;
      for (final png in await layerImages(plan)) {
        bitmaps.add(await _bitmap(png));
      }
      final frameSize = Size(width.toDouble(), height.toDouble());
      final looks = {for (final (i, look) in plan.looks.indexed) look: i};

      final frames = <Mp4Frame>[];
      Uint8List? description;
      Object? failed;
      final done = Completer<void>();
      final made = encoder = web.VideoEncoder(
        web.VideoEncoderInit(
          output: ((web.EncodedVideoChunk chunk, JSObject? metadata) {
            final bytes = JSUint8Array.withLength(chunk.byteLength);
            chunk.copyTo(bytes);
            frames.add((
              bytes: Uint8List.fromList(bytes.toDart),
              micros: chunk.timestamp,
              key: chunk.type == 'key',
            ));
            final config = metadata?.getProperty<JSObject?>(
              'decoderConfig'.toJS,
            );
            final told = config?.getProperty<JSObject?>('description'.toJS);
            if (description == null && told != null) {
              description = _bytesOf(told);
            }
          }).toJS,
          error: ((JSAny? e) {
            failed ??= e ?? 'the encoder failed';
            if (!done.isCompleted) done.complete();
          }).toJS,
        ),
      );
      made.configure(config);

      player.muted = true;
      await _seek(player, start);

      // The time of the last frame encoded, and of the last key frame.
      int? last;
      int? lastKey;
      var (encoded, missed) = (0, 0);
      int? presented;
      void encode(double mediaTime) {
        // The frame showing as the kept part starts is its first, at 0,
        // whenever in the video it began.
        final seconds = max(0.0, mediaTime - start);
        final micros = (seconds * 1e6).round();
        if (last case final was? when micros <= was) return;
        final out = Duration(microseconds: micros);
        _paint(context, player, plan, bitmaps, looks, frameSize, out);
        final frame = web.VideoFrame(
          canvas,
          web.VideoFrameInit(timestamp: micros),
        );
        // A key frame every two seconds, to seek to.
        final key = lastKey == null || micros - lastKey! >= _keyEvery;
        made.encode(frame, web.VideoEncoderEncodeOptions(keyFrame: key));
        frame.close();
        last = micros;
        if (key) lastKey = micros;
        encoded++;
        progress((seconds / clip).clamp(0, 1).toDouble());
      }

      // Waiting, paused: the page hidden (no frame is told then), or the
      // encoder behind.
      var held = false;
      void hold() {
        if (done.isCompleted) return;
        final hidden = web.document.visibilityState == 'hidden';
        final wait = hidden || made.encodeQueueSize > (held ? 2 : _queue);
        if (wait == held) return;
        held = wait;
        if (wait) {
          player.pause();
        } else {
          unawaited(player.play().toDart.then<void>((_) {}, onError: (_) {}));
        }
      }

      void finish() {
        if (!done.isCompleted) done.complete();
      }

      late final JSFunction onFrame;
      onFrame = ((num _, _FrameTold told) {
        if (done.isCompleted) return;
        final at = told.mediaTime.toDouble();
        if (at >= end - _endSlack) {
          finish();
          return;
        }
        // The frames shown since the last one told that went by untold.
        final count = told.presentedFrames;
        if (presented case final was? when count > was + 1) {
          missed += count - was - 1;
        }
        presented = count;
        try {
          encode(at);
        } on Object catch (e) {
          failed ??= e;
          finish();
          return;
        }
        hold();
        _FrameCallbacks(player).requestVideoFrameCallback(onFrame);
      }).toJS;

      encode(start);
      _FrameCallbacks(player).requestVideoFrameCallback(onFrame);
      player.onended = ((web.Event _) => finish()).toJS;
      await player.play().toDart;
      // The end, should no frame be told at it; and what holds it back.
      watch = Timer.periodic(const Duration(milliseconds: 50), (_) {
        if (player.ended || player.currentTime >= end) {
          finish();
        } else {
          hold();
        }
      });
      await done.future;
      watch.cancel();
      player.pause();
      if (failed == null) await made.flush().toDart;
      if (failed != null) throw StateError('H.264: $failed');
      final avc = description;
      if (avc == null || frames.isEmpty) {
        throw StateError('H.264: the encoder made nothing');
      }
      lastVideo = (way: WebVideoWay.encoder, frames: encoded, missed: missed);
      debugPrint(
        'TabCam: video edit: $encoded frames encoded, $missed not caught',
      );
      progress(1);
      final bytes = mp4Bytes(
        Mp4Picture(
          frames: frames,
          width: width,
          height: height,
          config: avc,
          micros: (clip * 1e6).round(),
        ),
        sound: sound,
      );
      return XFile.fromData(
        bytes,
        name: 'edit.${EditFormat.mp4.extension}',
        mimeType: EditFormat.mp4.mimeType,
      );
    } finally {
      watch?.cancel();
      if (encoder != null && encoder.state != 'closed') encoder.close();
      for (final bitmap in bitmaps) {
        bitmap.close();
      }
      for (final element in elements) {
        element.pause();
        element.removeAttribute('src');
      }
      for (final url in urls) {
        web.URL.revokeObjectURL(url);
      }
    }
  }

  /// A key frame at least this often, in millionths of a second.
  static const _keyEvery = 2000000;

  /// The most frames the encoder may have waiting before the video
  /// waits for it.
  static const _queue = 8;

  /// A frame told this close to the kept part's end, in seconds, is past
  /// it (a time's rounding).
  static const _endSlack = 0.0005;

  /// [png] as a bitmap to draw.
  static Future<web.ImageBitmap> _bitmap(Uint8List png) => web.window
      .createImageBitmap(
        web.Blob([png.toJS].toJS, web.BlobPropertyBag(type: 'image/png')),
      )
      .toDart;

  /// A file longer than this is decoded at [_longRate], and a kept part
  /// longer than this is mixed at it for the video, so the decoded sound
  /// fits in memory (about 384 KB a second at 48 kHz in stereo, 176 KB at
  /// 22.05 kHz). decodeAudioData decodes a whole file, whatever part of
  /// it is used, so it's the file's length that counts.
  static const _longest = Duration(minutes: 8);
  static const _longRate = 22050;

  /// A video longer than this has its own sound streamed as it plays in a
  /// render with the picture ([streamedOver]): decoded whole, even at
  /// [_longRate], it would take more than about 170 MB.
  static const _streamedOver = Duration(minutes: 16);

  /// [file]'s sound, decoded whole (as decodeAudioData does), at a rate
  /// that keeps a file [length] long in memory ([_longest]), with where
  /// it starts in the file (a WebM's sound often starts some tens of ms
  /// after the file does, [webmSoundStart]: the decoder gives it from its
  /// first sample, a player plays it from where it starts). Throws when
  /// it won't decode (a file without sound, or the browser can't).
  static Future<_Sound> _decode(XFile file, Duration length) async {
    final rate = length > _longest ? _longRate : _rate;
    final decoder = web.OfflineAudioContext(1.toJS, 1, rate);
    final bytes = await file.readAsBytes();
    final lead = webmSoundStart(bytes) ?? Duration.zero;
    // A copy: decodeAudioData takes the buffer it's given away.
    final buffer = await decoder
        .decodeAudioData(Uint8List.fromList(bytes).buffer.toJS)
        .toDart;
    return (buffer: buffer, lead: lead);
  }

  /// The plan's song, decoded (its file once), when it's heard: at the
  /// lower rate for a kept part over [_longest] (its length unknown here,
  /// a song that long is taken to be at least as long).
  static Future<_Sound?> _songSound(RenderPlan plan) async {
    final song = plan.song;
    if (song == null || song.volume <= 0 || song.clips.isEmpty) return null;
    return _decode(
      song.file ?? (throw ArgumentError('A song lane needs a file')),
      plan.length,
    );
  }

  /// The plan's two lanes, decoded ([ownSound], the whole video's sound;
  /// [songSound], the song's), mixed offline at [rate], as long as the
  /// kept part: the own lane from the kept part's start, each of the
  /// song's clips where it starts, each through a gain node at its lane's
  /// volume, after its channels and balance ([_stereo]) and its
  /// instruments ([_stems]; the mix is in stereo with either), each sound
  /// at its times in its file (a sound that starts
  /// after its file does, [_Sound.lead], is that much earlier in its
  /// buffer, so both lanes are where their players play them, to the
  /// sample); with fades, all through one more gain that rises from 0 over
  /// the fade in and falls back to 0 over the fade out (straight lines,
  /// as the picture's). Null when there's nothing to mix.
  static Future<web.AudioBuffer?> _mixdown(
    RenderPlan plan,
    _Sound? ownSound,
    _Sound? songSound,
    int rate,
  ) async {
    final own = plan.own;
    final song = plan.song;
    if (ownSound == null && songSound == null) return null;
    final channels =
        (own != null && !own.asRecorded) || (song != null && !song.asRecorded)
        ? 2
        : [
            ?ownSound?.buffer.numberOfChannels,
            ?songSound?.buffer.numberOfChannels,
          ].fold<int>(1, max).clamp(1, 2);
    final clip = plan.length.inMilliseconds / 1000;
    final context = web.OfflineAudioContext(
      channels.toJS,
      max(1, (clip * rate).ceil()),
      rate,
    );
    final web.AudioNode out = _faded(context, plan.fades, clip);
    // Each lane's way into the mix: its gain, after its channels and
    // balance, then its instruments; made once per lane, all its clips
    // through it.
    web.AudioNode laneInto(double volume, LaneStereo stereo, LaneStems stems) {
      if (volume == 1) {
        return _stereo(context, stereo, _stems(context, stems, out));
      }
      final gain = context.createGain()..gain.value = volume;
      gain.connect(out);
      return _stereo(context, stereo, _stems(context, stems, gain));
    }

    void play(
      _Sound sound,
      web.AudioNode into,
      Duration at,
      Duration from,
      Duration length,
    ) {
      // In the buffer, the file's [from] is its lead earlier; what the
      // file has before its sound starts is silence.
      from -= sound.lead;
      if (from < Duration.zero) {
        at -= from;
        length += from;
        from = Duration.zero;
      }
      if (length <= Duration.zero) return;
      final player = context.createBufferSource()..buffer = sound.buffer;
      player.connect(into);
      player.start(
        at.inMilliseconds / 1000,
        from.inMilliseconds / 1000,
        length.inMilliseconds / 1000,
      );
    }

    if (own != null && ownSound != null) {
      final into = laneInto(own.volume, own.stereo, own.stems);
      play(ownSound, into, Duration.zero, plan.start, plan.length);
    }
    if (song != null && songSound != null && song.clips.isNotEmpty) {
      final into = laneInto(song.volume, song.stereo, song.stems);
      for (final c in song.clips) {
        play(songSound, into, c.at, c.from, c.to - c.from);
      }
    }
    return context.startRendering().toDart;
  }

  /// Where a lane goes into [into], with [stereo]: [into] itself when it's
  /// as recorded; else a node that makes its sound two channels (a
  /// one-channel sound on both sides), splits them, and sends each side of
  /// the output what [LaneStereo.matrix] says of each, merged into [into].
  static web.AudioNode _stereo(
    web.BaseAudioContext context,
    LaneStereo stereo,
    web.AudioNode into,
  ) {
    if (stereo.isStandard) return into;
    final upmix = _upmix(context);
    _matrix(context, upmix, stereo.matrix, into);
    return upmix;
  }

  /// A node that makes what goes into it two channels (a one-channel
  /// sound on both sides).
  static web.GainNode _upmix(web.BaseAudioContext context) =>
      context.createGain()
        ..channelCount = 2
        ..channelCountMode = 'explicit'
        ..channelInterpretation = 'speakers';

  /// [source]'s two channels into [into], each side of it what [matrix]
  /// (`[ll, lr, rl, rr]`, as [LaneStereo.matrix]) says of each.
  static void _matrix(
    web.BaseAudioContext context,
    web.AudioNode source,
    List<double> matrix,
    web.AudioNode into,
  ) {
    final [ll, lr, rl, rr] = matrix;
    final split = context.createChannelSplitter(2);
    final merge = context.createChannelMerger(2);
    source.connect(split);
    // From each of the sound's channels (0: left, 1: right) to each side.
    for (final (from, to, level) in [
      (0, 0, ll),
      (1, 0, lr),
      (0, 1, rl),
      (1, 1, rr),
    ]) {
      if (level == 0) continue;
      final gain = context.createGain()..gain.value = level;
      split.connect(gain, from);
      gain.connect(merge, 0, to);
    }
    merge.connect(into);
  }

  /// Where a lane goes into [into], split into its instruments at their
  /// levels ([LaneStems], [StemSplit]): [into] itself when that doesn't
  /// change its sound; else a node that makes it two channels (a
  /// one-channel sound on both sides, so its middle band is all vocals)
  /// and sends it through the crossover's IIR filters, the bass and the
  /// drums each at its gain, and the middle band through a matrix: its
  /// middle at the vocals' gain, its sides at the rest's. An instrument
  /// at 0 isn't made.
  static web.AudioNode _stems(
    web.BaseAudioContext context,
    LaneStems stems,
    web.AudioNode into,
  ) {
    final gains = stems.gains;
    if (gains == null) return into;
    double gain(Stem s) => gains[s.name] ?? 1;
    final bands = StemSplit.bands(context.sampleRate);
    final input = _upmix(context);
    web.AudioNode through(web.AudioNode from, List<List<double>> filters) {
      var node = from;
      for (final [b0, b1, b2, a1, a2] in filters) {
        final filter = context.createIIRFilter(
          [b0.toJS, b1.toJS, b2.toJS].toJS,
          [1.toJS, a1.toJS, a2.toJS].toJS,
        );
        node.connect(filter);
        node = filter;
      }
      return node;
    }

    void at(double level, web.AudioNode from) {
      final gain = context.createGain()..gain.value = level;
      from.connect(gain);
      gain.connect(into);
    }

    final bass = gain(Stem.bass);
    final drums = gain(Stem.drums);
    final vocals = gain(Stem.vocals);
    final other = gain(Stem.other);
    if (bass > 0) at(bass, through(input, bands.bass));
    if (drums == 0 && vocals == 0 && other == 0) return input;
    final above = through(input, bands.above);
    if (drums > 0) at(drums, through(above, bands.drums));
    if (vocals > 0 || other > 0) {
      final same = (vocals + other) / 2;
      final cross = (vocals - other) / 2;
      _matrix(context, through(above, bands.middle), [
        same,
        cross,
        cross,
        same,
      ], into);
    }
    return input;
  }

  /// Where [context]'s lanes go, [clip] seconds long: its destination,
  /// or, with [fades], a gain into it, ramped from 0 to 1 over the fade in
  /// and from 1 to 0 over the fade out ([Fades.levelAt]).
  static web.AudioNode _faded(
    web.BaseAudioContext context,
    Fades fades,
    double clip,
  ) {
    if (!fades.any) return context.destination;
    final gain = context.createGain();
    final level = gain.gain;
    final fadeIn = fades.fadeIn.inMicroseconds / 1e6;
    final fadeOut = fades.fadeOut.inMicroseconds / 1e6;
    level.setValueAtTime(fadeIn > 0 ? 0 : 1, 0);
    if (fadeIn > 0) level.linearRampToValueAtTime(1, fadeIn);
    if (fadeOut > 0) {
      level.setValueAtTime(1, max(fadeIn, clip - fadeOut));
      level.linearRampToValueAtTime(0, clip);
    }
    gain.connect(context.destination);
    return gain;
  }

  /// The plan's sound alone: the video's own (the kept part) and the song
  /// lane's clips (silence between them), decoded and mixed offline as
  /// long as the kept part, then made AAC in an M4A (or a WAV) as
  /// [_soundWay] says.
  Future<XFile> _sound(
    XFile video,
    RenderPlan plan,
    void Function(double done)? onProgress,
  ) async {
    final clip = plan.length.inMilliseconds / 1000;
    if (clip <= 0) throw StateError('nothing to keep');
    if (!plan.hasSound) {
      throw ArgumentError('A video without sound has no sound to save');
    }
    // Where it'll be recorded as it plays, the context it plays in is
    // started now, while Download's tap still lets it start: reading,
    // decoding and mixing a long video can outlast that.
    final early = await _soundWay(2);
    final playing = early == WebSoundWay.recorder ? _soundContext() : null;
    final started = playing?.resume().toDart.then<void>(
      (_) {},
      onError: (Object _) {},
    );
    try {
      return await _mix(video, plan, playing, started, onProgress);
    } finally {
      if (playing != null && playing.state != 'closed') {
        unawaited(
          playing.close().toDart.then<void>((_) {}, onError: (Object _) {}),
        );
      }
    }
  }

  /// [_sound]'s work: the lanes mixed offline as long as the kept part
  /// ([_mixdown]), then made AAC in an M4A (or a WAV); recorded, if so,
  /// in [playing], once [started].
  Future<XFile> _mix(
    XFile video,
    RenderPlan plan,
    web.AudioContext? playing,
    Future<void>? started,
    void Function(double done)? onProgress,
  ) async {
    const rate = _rate;
    // The video's own sound, decoded whole (there's no playing video to
    // stream it from here): one that won't decode fails the download, with
    // the browser's reason, rather than leaving the lane out unsaid.
    final own = plan.own;
    final ownSound = own == null || own.volume <= 0
        ? null
        : await _decode(
            video,
            plan.duration > Duration.zero ? plan.duration : plan.end,
          );
    final mixed =
        await _mixdown(plan, ownSound, await _songSound(plan), rate) ??
        (throw StateError('There is no sound in the kept part'));
    final samples = [
      for (var c = 0; c < mixed.numberOfChannels; c++)
        mixed.getChannelData(c).toDart,
    ];
    var way = await _soundWay(samples.length);
    Uint8List? made;
    switch (way) {
      case WebSoundWay.encoder:
        final (frames, description) = await _encode(samples, rate);
        made = m4aBytes(
          frames,
          sampleRate: rate,
          channels: samples.length,
          config: description,
          priming: await _priming(samples.length, description),
          length: mixed.length,
        );
      case WebSoundWay.recorder:
        final live = playing ?? _soundContext();
        try {
          made = await _record(live, started, mixed, onProgress);
        } on Object catch (e) {
          // The browser won't play it (no tap it counts) or record it:
          // a WAV, as where AAC can't be made, rather than nothing.
          debugPrint('TabCam: video edit: sound not recorded, a WAV: $e');
          way = WebSoundWay.wav;
        } finally {
          if (playing == null) {
            unawaited(
              live.close().toDart.then<void>((_) {}, onError: (Object _) {}),
            );
          }
        }
      case WebSoundWay.wav:
        break;
    }
    made ??= wavBytes(samples, rate);
    final format = way.format;
    return XFile.fromData(
      made,
      name: 'sound.${format.extension}',
      mimeType: format.mimeType,
    );
  }

  /// [samples] (a list a channel, all as long, at [rate]) encoded as
  /// AAC-LC by WebCodecs' AudioEncoder, a second at a time: its frames,
  /// and the decoder's description (null when the encoder gives none): an
  /// AudioSpecificConfig (Chrome's), or an ES descriptor that holds one
  /// (WebKit's), which [m4aBytes] takes either way.
  static Future<(List<Uint8List>, Uint8List?)> _encode(
    List<Float32List> samples,
    int rate,
  ) async {
    final channels = samples.length;
    final frames = <Uint8List>[];
    Uint8List? config;
    Object? failed;
    final encoder = _AudioEncoder(
      _AudioEncoderInit(
        output: ((_EncodedAudioChunk chunk, _ChunkMetadata? metadata) {
          final bytes = JSUint8Array.withLength(chunk.byteLength);
          chunk.copyTo(bytes);
          frames.add(Uint8List.fromList(bytes.toDart));
          final description = metadata?.decoderConfig?.description;
          if (config == null && description != null) {
            config = _bytesOf(description);
          }
        }).toJS,
        error: ((JSAny? e) {
          failed ??= e ?? 'the encoder failed';
        }).toJS,
      ),
    );
    try {
      encoder.configure(_aac(channels));
      final length = samples.first.length;
      for (var at = 0; at < length; at += rate) {
        final n = min(rate, length - at);
        // Each channel's piece, one after another.
        final planar = Float32List(n * channels);
        for (var c = 0; c < channels; c++) {
          planar.setRange(c * n, (c + 1) * n, samples[c], at);
        }
        final data = _AudioData(
          _AudioDataInit(
            format: 'f32-planar',
            sampleRate: rate,
            numberOfFrames: n,
            numberOfChannels: channels,
            timestamp: at * 1000000 ~/ rate,
            data: planar.toJS,
          ),
        );
        encoder.encode(data);
        data.close();
      }
      await encoder.flush().toDart;
    } finally {
      if (encoder.state != 'closed') encoder.close();
    }
    if (failed != null) throw StateError('AAC: $failed');
    return (frames, config);
  }

  /// The encoder's delay here: the samples of silence it puts before the
  /// sound (Apple's AAC encoder, under Chrome and Safari on a Mac, puts
  /// 2112), which the M4A's edit list skips. Measured once: a tone after
  /// [_lead] samples of silence, encoded, written and decoded, starts
  /// that much later. Not where the encoder's [description] is an ES
  /// descriptor (Safari's): that's Apple's encoder itself, whose delay is
  /// 2112, and nothing need be encoded to know it.
  static Future<int> _priming(int channels, Uint8List? description) {
    if (description != null && isEsDescriptor(description)) {
      return Future.value(_usualPriming);
    }
    return _primings[channels] ??= _measurePriming(channels);
  }

  static final _primings = <int, Future<int>>{};
  static const _lead = 4096;

  /// Apple's, where it can't be measured.
  static const _usualPriming = 2112;

  static Future<int> _measurePriming(int channels) async {
    try {
      final n = _lead + _rate ~/ 10;
      final tone = Float32List(n);
      for (var i = _lead; i < n; i++) {
        tone[i] = 0.5 * sin(2 * pi * 440 * (i - _lead) / _rate);
      }
      final (frames, description) = await _encode([
        for (var c = 0; c < channels; c++) tone,
      ], _rate);
      final file = m4aBytes(
        frames,
        sampleRate: _rate,
        channels: channels,
        config: description,
      );
      final decoder = web.OfflineAudioContext(channels.toJS, 1, _rate);
      final decoded = await decoder
          .decodeAudioData(Uint8List.fromList(file).buffer.toJS)
          .toDart;
      final onset = decoded
          .getChannelData(0)
          .toDart
          .indexWhere((s) => s.abs() > 0.05);
      if (onset < 0) return _usualPriming;
      return max(0, onset - _lead);
    } on Object catch (e) {
      debugPrint('TabCam: video edit: AAC delay unknown: $e');
      return _usualPriming;
    }
  }

  /// [mixed] played in [context] into a MediaRecorder as AAC in MP4, as
  /// long as it is (where the AudioEncoder can't make AAC: an older
  /// Safari). [started]: [context] asked to start, by Download's tap.
  static Future<Uint8List> _record(
    web.AudioContext context,
    Future<void>? started,
    web.AudioBuffer mixed,
    void Function(double done)? onProgress,
  ) async {
    Timer? timer;
    try {
      await (started ?? context.resume().toDart).timeout(
        const Duration(seconds: 2),
        onTimeout: () => null,
      );
      if (context.state != 'running') {
        throw StateError('the browser won\'t play sound here');
      }
      final sink = context.createMediaStreamDestination();
      final player = context.createBufferSource()..buffer = mixed;
      player.connect(sink);
      final recorder = web.MediaRecorder(
        sink.stream,
        web.MediaRecorderOptions(mimeType: soundRecorderType),
      );
      final chunks = <web.Blob>[];
      final stopped = Completer<void>();
      final ended = Completer<void>();
      recorder.ondataavailable = ((web.BlobEvent e) {
        if (e.data.size > 0) chunks.add(e.data);
      }).toJS;
      recorder.onstop = ((web.Event _) {
        if (!stopped.isCompleted) stopped.complete();
      }).toJS;
      player.onended = ((web.Event _) {
        if (!ended.isCompleted) ended.complete();
      }).toJS;
      recorder.start(1000);
      final began = context.currentTime;
      player.start();
      timer = Timer.periodic(const Duration(milliseconds: 200), (_) {
        final done = (context.currentTime - began) / mixed.duration;
        onProgress?.call(done.clamp(0, 1).toDouble());
      });
      await ended.future;
      if (recorder.state != 'inactive') recorder.stop();
      await stopped.future;
      final blob = web.Blob(
        chunks.toJS,
        web.BlobPropertyBag(type: EditFormat.m4a.mimeType),
      );
      return (await blob.arrayBuffer().toDart).toDart.asUint8List();
    } finally {
      timer?.cancel();
    }
  }

  @override
  Future<Duration?> length(XFile file) async {
    final urls = <String>[];
    final elements = <web.HTMLMediaElement>[];
    try {
      final element = await _load(file, urls, elements);
      return Duration(milliseconds: (element.duration * 1000).round());
    } finally {
      for (final element in elements) {
        element.pause();
        element.removeAttribute('src');
      }
      for (final url in urls) {
        web.URL.revokeObjectURL(url);
      }
    }
  }

  /// [file] in a hidden media element (a `<video>`, which plays sound
  /// files too), loaded enough to know its length and size.
  static Future<web.HTMLMediaElement> _load(
    XFile file,
    List<String> urls,
    List<web.HTMLMediaElement> elements,
  ) async {
    final bytes = await file.readAsBytes();
    final blob = web.Blob(
      [bytes.toJS].toJS,
      web.BlobPropertyBag(type: file.mimeType ?? ''),
    );
    final url = web.URL.createObjectURL(blob);
    urls.add(url);
    final element = web.document.createElement('video') as web.HTMLVideoElement
      ..preload = 'auto'
      ..playsInline = true
      ..src = url;
    elements.add(element);
    final loaded = Completer<void>();
    element.onloadeddata = ((web.Event _) {
      if (!loaded.isCompleted) loaded.complete();
    }).toJS;
    element.onerror = ((web.Event _) {
      if (!loaded.isCompleted) {
        loaded.completeError(StateError('${file.name} can\'t be played'));
      }
    }).toJS;
    element.load();
    await loaded.future.timeout(const Duration(seconds: 30));
    if (element.duration.isInfinite) {
      // A file the browser recorded (a take: MediaRecorder writes no
      // length) says it's endless until it's sought past its end; then
      // it knows.
      await _seek(element, 1e101);
      await _seek(element, 0);
    }
    if (element.duration.isNaN || element.duration.isInfinite) {
      throw StateError('${file.name} has no known length');
    }
    return element;
  }

  static Future<void> _seek(web.HTMLMediaElement element, double to) async {
    if ((element.currentTime - to).abs() < 0.001) return;
    final seeked = Completer<void>();
    element.onseeked = ((web.Event _) {
      if (!seeked.isCompleted) seeked.complete();
    }).toJS;
    element.currentTime = to;
    try {
      await seeked.future.timeout(const Duration(seconds: 10));
    } finally {
      element.onseeked = null;
    }
  }
}

/// Why a video isn't made with the encoders ([WebVideoEditor._encoded]),
/// told before anything is encoded.
class _NotEncoded implements Exception {
  const _NotEncoded(this.why);
  final String why;
}

/// What requestVideoFrameCallback tells of the frame shown: its time in
/// the video, and how many the video has shown.
extension type _FrameTold._(JSObject _) implements JSObject {
  external num get mediaTime;
  external int get presentedFrames;
}

extension type _FrameCallbacks(web.HTMLVideoElement _) implements JSObject {
  external int requestVideoFrameCallback(JSFunction callback);
}

// WebCodecs' audio encoding, which package:web doesn't have yet.

@JS('AudioEncoder')
extension type _AudioEncoder._(JSObject _) implements JSObject {
  external factory _AudioEncoder(_AudioEncoderInit init);
  external static JSPromise<_AudioEncoderSupport> isConfigSupported(
    _AudioEncoderConfig config,
  );
  external String get state;
  external void configure(_AudioEncoderConfig config);
  external void encode(_AudioData data);
  external JSPromise<JSAny?> flush();
  external void close();
}

extension type _AudioEncoderInit._(JSObject _) implements JSObject {
  external factory _AudioEncoderInit({
    required JSFunction output,
    required JSFunction error,
  });
}

extension type _AudioEncoderConfig._(JSObject _) implements JSObject {
  external factory _AudioEncoderConfig({
    required String codec,
    required int sampleRate,
    required int numberOfChannels,
    required int bitrate,
  });
}

extension type _AudioEncoderSupport._(JSObject _) implements JSObject {
  external bool get supported;
}

@JS('AudioData')
extension type _AudioData._(JSObject _) implements JSObject {
  external factory _AudioData(_AudioDataInit init);
  external void close();
}

extension type _AudioDataInit._(JSObject _) implements JSObject {
  external factory _AudioDataInit({
    required String format,
    required int sampleRate,
    required int numberOfFrames,
    required int numberOfChannels,
    required int timestamp,
    required JSObject data,
  });
}

extension type _EncodedAudioChunk._(JSObject _) implements JSObject {
  external int get byteLength;
  external void copyTo(JSObject destination);
}

extension type _ChunkMetadata._(JSObject _) implements JSObject {
  external _DecoderConfig? get decoderConfig;
}

extension type _DecoderConfig._(JSObject _) implements JSObject {
  /// An ArrayBuffer or a view of one.
  external JSObject? get description;
}

/// A copy of the bytes of [source], an ArrayBuffer or a view of one.
Uint8List _bytesOf(JSObject source) {
  if (source.has('buffer')) {
    final buffer = source.getProperty<JSArrayBuffer>('buffer'.toJS).toDart;
    int number(String name) =>
        source.getProperty<JSNumber>(name.toJS).toDartInt;
    return Uint8List.fromList(
      buffer.asUint8List(number('byteOffset'), number('byteLength')),
    );
  }
  return Uint8List.fromList(_Bytes(source).toDart);
}

/// A view of an ArrayBuffer's bytes.
@JS('Uint8Array')
extension type _Bytes._(JSUint8Array _) implements JSUint8Array {
  external factory _Bytes(JSObject source);
}
