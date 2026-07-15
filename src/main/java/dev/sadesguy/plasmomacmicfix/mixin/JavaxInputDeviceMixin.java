package dev.sadesguy.plasmomacmicfix.mixin;

import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Redirect;
import su.plo.voice.client.audio.device.JavaxInputDevice;

/**
 * Backports plasmoapp/plasmo-voice@626101f to Plasmo Voice 2.0.9.
 *
 * <p>The 2.0.9 implementation accidentally executes its close block only when
 * the Java Sound line is already closed. Inverting the result at this single
 * call site restores the intended {@code if (isOpen())} condition without
 * replacing the Plasmo Voice jar.</p>
 */
@Mixin(value = JavaxInputDevice.class, remap = false)
public abstract class JavaxInputDeviceMixin {

    @Redirect(
            method = "close",
            at = @At(
                    value = "INVOKE",
                    target = "Lsu/plo/voice/client/audio/device/JavaxInputDevice;isOpen()Z",
                    remap = false
            ),
            require = 1,
            remap = false
    )
    private boolean plasmoMacMicFix$correctCloseCondition(JavaxInputDevice instance) {
        return !instance.isOpen();
    }
}
