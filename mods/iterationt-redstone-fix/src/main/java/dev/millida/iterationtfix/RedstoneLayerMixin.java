package dev.millida.iterationtfix;

import java.util.HashMap;
import java.util.Map;
import java.util.regex.Pattern;
import net.irisshaders.iris.Iris;
import net.irisshaders.iris.shaderpack.materialmap.BlockRenderType;
import net.irisshaders.iris.shaderpack.materialmap.WorldRenderingSettings;
import net.minecraft.world.level.block.Block;
import net.minecraft.world.level.block.Blocks;
import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.Unique;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.ModifyVariable;

@Mixin(value = WorldRenderingSettings.class, remap = false)
public abstract class RedstoneLayerMixin {
    @Unique
    private static final Pattern ITERATIONT_REDSTONE$PACK =
            Pattern.compile("^iteration[ _-]*t(?:[0-9 ._-].*)?$", Pattern.CASE_INSENSITIVE);

    @ModifyVariable(method = "setBlockTypeIds(Ljava/util/Map;)V", at = @At("HEAD"), argsOnly = true)
    private Map<Block, BlockRenderType> iterationtRedstone$forceCutout(Map<Block, BlockRenderType> layers) {
        String pack = Iris.getCurrentPackName();
        if (layers == null || pack == null || !ITERATIONT_REDSTONE$PACK.matcher(pack).matches()) {
            return layers;
        }

        BlockRenderType wireLayer = layers.get(Blocks.REDSTONE_WIRE);
        if (wireLayer != null && wireLayer != BlockRenderType.TRANSLUCENT) {
            return layers;
        }

        Map<Block, BlockRenderType> adjustedLayers = new HashMap<>(layers);
        adjustedLayers.put(Blocks.REDSTONE_WIRE, BlockRenderType.CUTOUT);
        return adjustedLayers;
    }
}
