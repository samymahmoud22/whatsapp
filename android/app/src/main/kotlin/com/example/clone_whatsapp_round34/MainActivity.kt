package com.example.clone_whatsapp_round34

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioManager
import android.media.AudioTrack
import android.media.MediaPlayer
import android.media.MediaRecorder
import android.media.ToneGenerator
import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import kotlin.concurrent.thread

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.clone_whatsapp.audio"

    private var activeRecorder: MediaRecorder? = null
    private var currentRecordingPath: String? = null
    private var isRecorderPaused = false

    private var activePlayer: MediaPlayer? = null
    private var isAudioPlaying = false
    private var activeTrack: AudioTrack? = null

    @Volatile
    private var isRinging = false
    private var ringThread: Thread? = null
    private var activeToneGenerator: ToneGenerator? = null

    private var audioChannel: MethodChannel? = null
    private val mainHandler = Handler(Looper.getMainLooper())

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        audioChannel = channel

        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "startRecording" -> {
                    startVoiceRecording(result)
                }
                "pauseRecording" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N &&
                        activeRecorder != null &&
                        !isRecorderPaused
                    ) {
                        try {
                            activeRecorder?.pause()
                            isRecorderPaused = true
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("PAUSE_FAILED", e.message, null)
                        }
                    } else {
                        result.success(false)
                    }
                }
                "resumeRecording" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N &&
                        activeRecorder != null &&
                        isRecorderPaused
                    ) {
                        try {
                            activeRecorder?.resume()
                            isRecorderPaused = false
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("RESUME_FAILED", e.message, null)
                        }
                    } else {
                        result.success(false)
                    }
                }
                "getAmplitude" -> {
                    val amp = try {
                        if (activeRecorder != null && !isRecorderPaused) {
                            activeRecorder?.maxAmplitude ?: 0
                        } else {
                            0
                        }
                    } catch (_: Exception) {
                        0
                    }
                    result.success(amp)
                }
                "stopRecording" -> {
                    val info = stopVoiceRecording(deleteFile = false)
                    result.success(info)
                }
                "cancelRecording" -> {
                    stopVoiceRecording(deleteFile = true)
                    result.success(true)
                }
                "playAudioFile" -> {
                    val path = call.argument<String>("path")
                    val speed = call.argument<Double>("speed") ?: 1.0
                    val seekMs = call.argument<Int>("seekMs") ?: 0
                    val duration = call.argument<Int>("duration") ?: 3
                    playAudioOrFallback(path, duration, speed, seekMs, result)
                }
                "setPlaybackSpeed" -> {
                    val speed = (call.argument<Double>("speed") ?: 1.0).toFloat().coerceIn(0.5f, 3.0f)
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && activePlayer != null) {
                        try {
                            val wasPlaying = activePlayer?.isPlaying == true
                            val params = activePlayer!!.playbackParams
                            params.speed = speed
                            activePlayer?.playbackParams = params
                            if (!wasPlaying && activePlayer?.isPlaying == true) {
                                activePlayer?.pause()
                            }
                            result.success(true)
                        } catch (_: Exception) {
                            result.success(false)
                        }
                    } else {
                        result.success(false)
                    }
                }
                "playVoiceNoteTone" -> {
                    val duration = call.argument<Int>("duration") ?: 3
                    val speed = call.argument<Double>("speed") ?: 1.0
                    playVoiceAudio(duration, speed)
                    result.success(true)
                }
                "stopAudio" -> {
                    stopVoiceAudio()
                    result.success(true)
                }
                "startRingback" -> {
                    startRingbackTone()
                    result.success(true)
                }
                "stopRingback" -> {
                    stopRingbackTone()
                    result.success(true)
                }
                "setSpeakerphone" -> {
                    val enabled = call.argument<Boolean>("enabled") ?: false
                    try {
                        val audioManager = getSystemService(Context.AUDIO_SERVICE) as? AudioManager
                        @Suppress("DEPRECATION")
                        audioManager?.isSpeakerphoneOn = enabled
                        result.success(true)
                    } catch (_: Exception) {
                        result.success(false)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun startVoiceRecording(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M &&
            checkSelfPermission(Manifest.permission.RECORD_AUDIO) != PackageManager.PERMISSION_GRANTED
        ) {
            result.error("PERMISSION_DENIED", "Microphone permission not granted", null)
            return
        }

        stopVoiceAudio()
        stopVoiceRecording(deleteFile = true)

        try {
            val dir = File(filesDir, "voice_notes").apply {
                if (!exists()) mkdirs()
            }
            val outputFile = File(dir, "voice_${System.currentTimeMillis()}.m4a")

            val recorder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                MediaRecorder(this)
            } else {
                @Suppress("DEPRECATION")
                MediaRecorder()
            }

            recorder.apply {
                setAudioSource(MediaRecorder.AudioSource.MIC)
                setOutputFormat(MediaRecorder.OutputFormat.MPEG_4)
                setAudioEncoder(MediaRecorder.AudioEncoder.AAC)
                setAudioEncodingBitRate(128000)
                setAudioSamplingRate(44100)
                setOutputFile(outputFile.absolutePath)
                prepare()
                start()
            }

            activeRecorder = recorder
            currentRecordingPath = outputFile.absolutePath
            isRecorderPaused = false
            result.success(outputFile.absolutePath)
        } catch (e: Exception) {
            stopVoiceRecording(deleteFile = true)
            result.error("RECORD_START_FAILED", e.message ?: "Unable to start microphone recorder", null)
        }
    }

    private fun stopVoiceRecording(deleteFile: Boolean): Map<String, Any?> {
        val recorder = activeRecorder
        val path = currentRecordingPath
        activeRecorder = null
        currentRecordingPath = null
        isRecorderPaused = false

        if (recorder != null) {
            try {
                recorder.stop()
            } catch (_: Exception) {
                // Ignore RuntimeException when stopped immediately after start
            }
            try {
                recorder.reset()
            } catch (_: Exception) {}
            try {
                recorder.release()
            } catch (_: Exception) {}
        }

        if (path == null) {
            return mapOf("path" to null, "exists" to false, "size" to 0L)
        }

        val file = File(path)
        if (deleteFile || !file.exists() || file.length() == 0L) {
            try {
                if (file.exists()) file.delete()
            } catch (_: Exception) {}
            return mapOf("path" to null, "exists" to false, "size" to 0L)
        }

        return mapOf(
            "path" to file.absolutePath,
            "exists" to true,
            "size" to file.length()
        )
    }

    private fun playAudioOrFallback(
        path: String?,
        durationSec: Int,
        speed: Double,
        seekMs: Int,
        result: MethodChannel.Result
    ) {
        stopVoiceAudio()

        if (!path.isNullOrBlank()) {
            val file = File(path)
            if (file.exists() && file.length() > 0L) {
                try {
                    val player = MediaPlayer().apply {
                        setAudioAttributes(
                            AudioAttributes.Builder()
                                .setUsage(AudioAttributes.USAGE_MEDIA)
                                .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
                                .build()
                        )
                        setDataSource(file.absolutePath)
                        prepare()
                    }
                    activePlayer = player

                    val totalDurationMs = player.duration.coerceAtLeast(500)
                    if (seekMs in 1 until totalDurationMs) {
                        player.seekTo(seekMs)
                    }

                    player.setOnCompletionListener {
                        stopVoiceAudio()
                        mainHandler.post {
                            try {
                                audioChannel?.invokeMethod("onPlaybackCompleted", mapOf("path" to path))
                            } catch (_: Exception) {}
                        }
                    }

                    player.start()

                    val safeSpeed = speed.toFloat().coerceIn(0.5f, 3.0f)
                    if (safeSpeed != 1.0f && Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                        try {
                            player.playbackParams = player.playbackParams.setSpeed(safeSpeed)
                        } catch (_: Exception) {}
                    }

                    result.success(
                        mapOf(
                            "started" to true,
                            "isRealFile" to true,
                            "durationMs" to totalDurationMs
                        )
                    )
                    return
                } catch (_: Exception) {
                    stopVoiceAudio()
                }
            }
        }

        playVoiceAudio(durationSec, speed)
        result.success(
            mapOf(
                "started" to true,
                "isRealFile" to false,
                "durationMs" to durationSec * 1000
            )
        )
    }

    private fun stopVoiceAudio() {
        isAudioPlaying = false
        try {
            activePlayer?.stop()
        } catch (_: Exception) {}
        try {
            activePlayer?.reset()
        } catch (_: Exception) {}
        try {
            activePlayer?.release()
        } catch (_: Exception) {}
        activePlayer = null

        try {
            activeTrack?.stop()
            activeTrack?.release()
        } catch (_: Exception) {}
        activeTrack = null
    }

    private fun playVoiceAudio(durationSec: Int, speed: Double) {
        stopVoiceAudio()
        isAudioPlaying = true

        thread {
            try {
                val sampleRate = 16000
                val totalSamples = (durationSec * sampleRate / speed).toInt().coerceAtLeast(sampleRate)
                val bufferSize = AudioTrack.getMinBufferSize(
                    sampleRate,
                    AudioFormat.CHANNEL_OUT_MONO,
                    AudioFormat.ENCODING_PCM_16BIT
                ).coerceAtLeast(sampleRate / 10)

                val track = AudioTrack(
                    AudioManager.STREAM_MUSIC,
                    sampleRate,
                    AudioFormat.CHANNEL_OUT_MONO,
                    AudioFormat.ENCODING_PCM_16BIT,
                    bufferSize,
                    AudioTrack.MODE_STREAM
                )
                activeTrack = track
                track.play()

                val chunk = ShortArray(sampleRate / 10)
                var phase1 = 0.0
                var phase2 = 0.0
                var samplesWritten = 0

                val formants = doubleArrayOf(350.0, 480.0, 600.0, 420.0, 520.0, 380.0)

                while (isAudioPlaying && samplesWritten < totalSamples) {
                    val fIndex = ((samplesWritten.toDouble() / totalSamples) * formants.size).toInt().coerceIn(0, formants.size - 1)
                    val freq1 = formants[fIndex]
                    val freq2 = freq1 * 1.5

                    for (i in chunk.indices) {
                        val envelope = Math.sin((samplesWritten + i) * 0.008).coerceIn(0.2, 1.0)
                        val val1 = Math.sin(phase1)
                        val val2 = Math.sin(phase2) * 0.4
                        val sample = ((val1 + val2) * 6000 * envelope).toInt().coerceIn(-32767, 32767).toShort()
                        chunk[i] = sample
                        phase1 += 2.0 * Math.PI * freq1 / sampleRate
                        phase2 += 2.0 * Math.PI * freq2 / sampleRate
                    }

                    track.write(chunk, 0, chunk.size)
                    samplesWritten += chunk.size
                }

                track.stop()
                track.release()
            } catch (e: Exception) {
                try {
                    val tone = ToneGenerator(AudioManager.STREAM_MUSIC, 65)
                    tone.startTone(ToneGenerator.TONE_PROP_BEEP, (durationSec * 1000 / speed).toInt().coerceAtMost(5000))
                } catch (_: Exception) {}
            }
            isAudioPlaying = false
            activeTrack = null
        }
    }

    private fun startRingbackTone() {
        stopRingbackTone()
        isRinging = true
        ringThread = thread {
            try {
                val generator = ToneGenerator(AudioManager.STREAM_MUSIC, 55)
                activeToneGenerator = generator
                while (isRinging && !Thread.currentThread().isInterrupted) {
                    generator.startTone(ToneGenerator.TONE_SUP_RINGTONE, 900)
                    Thread.sleep(2400)
                }
            } catch (_: Exception) {}
        }
    }

    private fun stopRingbackTone() {
        isRinging = false
        try {
            ringThread?.interrupt()
        } catch (_: Exception) {}
        ringThread = null
        try {
            activeToneGenerator?.stopTone()
            activeToneGenerator?.release()
        } catch (_: Exception) {}
        activeToneGenerator = null
    }

    override fun onDestroy() {
        stopVoiceRecording(deleteFile = true)
        stopVoiceAudio()
        stopRingbackTone()
        super.onDestroy()
    }
}
