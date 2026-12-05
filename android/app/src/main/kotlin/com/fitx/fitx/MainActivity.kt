package com.fitx.fitx

import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioManager
import android.media.AudioTrack
import android.os.Build
import android.view.SoundEffectConstants
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors
import kotlin.math.PI
import kotlin.math.exp
import kotlin.math.max
import kotlin.math.min
import kotlin.math.sin

class MainActivity : FlutterActivity() {
    companion object {
        private const val AUDIO_CHANNEL = "com.fitx.fitx/radial_audio"
        private const val POOL_SIZE = 4
        private const val SAMPLE_RATE = 44100
    }

    private val audioExecutor: ExecutorService = Executors.newSingleThreadExecutor()
    private val trackPool = arrayOfNulls<AudioTrack>(POOL_SIZE)
    private var poolCursor = 0
    @Volatile
    private var poolReady = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        audioExecutor.execute { initLowLatencyTracks() }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            AUDIO_CHANNEL,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "playTick" -> {
                    // Acknowledge immediately so Flutter pointer/Choreographer frames never stall.
                    result.success(null)
                    audioExecutor.execute { playRadialTick() }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun initLowLatencyTracks() {
        val pcmBytes = buildCrispTickPcm16()
        val minBuf = AudioTrack.getMinBufferSize(
            SAMPLE_RATE,
            AudioFormat.CHANNEL_OUT_MONO,
            AudioFormat.ENCODING_PCM_16BIT,
        )
        val bufSize = if (minBuf > 0) max(minBuf, pcmBytes.size) else pcmBytes.size
        val padded = ByteArray(bufSize)
        System.arraycopy(pcmBytes, 0, padded, 0, pcmBytes.size)

        val attrs = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_GAME)
            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
            .build()

        val format = AudioFormat.Builder()
            .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
            .setSampleRate(SAMPLE_RATE)
            .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
            .build()

        var anyReady = false
        for (i in 0 until POOL_SIZE) {
            try {
                val builder = AudioTrack.Builder()
                    .setAudioAttributes(attrs)
                    .setAudioFormat(format)
                    .setTransferMode(AudioTrack.MODE_STATIC)
                    .setBufferSizeInBytes(padded.size)

                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    builder.setPerformanceMode(AudioTrack.PERFORMANCE_MODE_LOW_LATENCY)
                }

                val track = builder.build()
                if (track.state == AudioTrack.STATE_INITIALIZED) {
                    track.write(padded, 0, padded.size)
                    track.setVolume(1.0f)
                    trackPool[i] = track
                    anyReady = true
                } else {
                    track.release()
                }
            } catch (_: Throwable) {
                // Skip slot cleanly if AudioTrack fails on a constrained device.
            }
        }
        poolReady = anyReady
    }

    private fun playRadialTick() {
        if (poolReady) {
            val idx = poolCursor
            poolCursor = (poolCursor + 1) % POOL_SIZE
            val track = trackPool[idx]
            if (track != null && track.state == AudioTrack.STATE_INITIALIZED) {
                try {
                    if (track.playState != AudioTrack.PLAYSTATE_STOPPED) {
                        track.stop()
                    }
                    track.reloadStaticData()
                    track.play()
                    return
                } catch (_: Throwable) {
                    // Fall through to system click on error.
                }
            }
        }
        val audioManager = getSystemService(AUDIO_SERVICE) as? AudioManager
        audioManager?.playSoundEffect(SoundEffectConstants.CLICK, 1.0f)
    }

    private fun buildCrispTickPcm16(): ByteArray {
        val numSamples = 620 // ~14 ms crisp tactile mechanical detent
        val pcm = ByteArray(numSamples * 2)
        for (i in 0 until numSamples) {
            val t = i.toDouble() / SAMPLE_RATE
            val attack = min(1.0, t / 0.00018)
            val transient = 0.55 * sin(2.0 * PI * 2600.0 * t) * exp(-t * 850.0)
            val clickBody = 0.45 * sin(2.0 * PI * 1150.0 * t) * exp(-t * 360.0)
            val raw = (attack * (transient + clickBody) * 31000.0).toInt()
            val sample = raw.coerceIn(-32767, 32767)
            pcm[i * 2] = (sample and 0xFF).toByte()
            pcm[i * 2 + 1] = ((sample ushr 8) and 0xFF).toByte()
        }
        return pcm
    }

    override fun onDestroy() {
        audioExecutor.execute {
            for (i in 0 until POOL_SIZE) {
                try {
                    trackPool[i]?.release()
                } catch (_: Throwable) {
                }
                trackPool[i] = null
            }
        }
        audioExecutor.shutdown()
        super.onDestroy()
    }
}
