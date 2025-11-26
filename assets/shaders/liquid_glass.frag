#version 460 core

#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uBlurIntensity;
uniform float uOpacity;
uniform float uTime;
uniform vec4 uBorderColor;
uniform float uBorderWidth;
uniform vec3 uLightPosition;
uniform float uDistortion;
uniform float uReflection;
uniform float uRefraction;
uniform vec4 uBackgroundColor;

out vec4 fragColor;

// Simplex noise for texture
vec3 mod289(vec3 x) {
    return x - floor(x * (1.0 / 289.0)) * 289.0;
}

vec4 mod289(vec4 x) {
    return x - floor(x * (1.0 / 289.0)) * 289.0;
}

vec4 permute(vec4 x) {
    return mod289(((x * 34.0) + 1.0) * x);
}

vec4 taylorInvSqrt(vec4 r) {
    return 1.79284291400159 - 0.85373472095314 * r;
}

float snoise(vec3 v) {
    const vec2 C = vec2(1.0 / 6.0, 1.0 / 3.0);
    const vec4 D = vec4(0.0, 0.5, 1.0, 2.0);

    vec3 i = floor(v + dot(v, C.yyy));
    vec3 x0 = v - i + dot(i, C.xxx);

    vec3 g = step(x0.yzx, x0.xyz);
    vec3 l = 1.0 - g;
    vec3 i1 = min(g.xyz, l.zxy);
    vec3 i2 = max(g.xyz, l.zxy);

    vec3 x1 = x0 - i1 + C.xxx;
    vec3 x2 = x0 - i2 + C.yyy;
    vec3 x3 = x0 - D.yyy;

    i = mod289(i);
    vec4 p = permute(permute(permute(
        i.z + vec4(0.0, i1.z, i2.z, 1.0)) +
        i.y + vec4(0.0, i1.y, i2.y, 1.0)) +
        i.x + vec4(0.0, i1.x, i2.x, 1.0));

    float n_ = 0.142857142857;
    vec3 ns = n_ * D.wyz - D.xzx;

    vec4 j = p - 49.0 * floor(p * ns.z * ns.z);

    vec4 x_ = floor(j * ns.z);
    vec4 y_ = floor(j - 7.0 * x_);

    vec4 x = x_ * ns.x + ns.yyyy;
    vec4 y = y_ * ns.x + ns.yyyy;
    vec4 h = 1.0 - abs(x) - abs(y);

    vec4 b0 = vec4(x.xy, y.xy);
    vec4 b1 = vec4(x.zw, y.zw);

    vec4 s0 = floor(b0) * 2.0 + 1.0;
    vec4 s1 = floor(b1) * 2.0 + 1.0;
    vec4 sh = -step(h, vec4(0.0));

    vec4 a0 = b0.xzyw + s0.xzyw * sh.xxyy;
    vec4 a1 = b1.xzyw + s1.xzyw * sh.zzww;

    vec3 p0 = vec3(a0.xy, h.x);
    vec3 p1 = vec3(a0.zw, h.y);
    vec3 p2 = vec3(a1.xy, h.z);
    vec3 p3 = vec3(a1.zw, h.w);

    vec4 norm = taylorInvSqrt(vec4(dot(p0, p0), dot(p1, p1), dot(p2, p2), dot(p3, p3)));
    p0 *= norm.x;
    p1 *= norm.y;
    p2 *= norm.z;
    p3 *= norm.w;

    vec4 m = max(0.6 - vec4(dot(x0, x0), dot(x1, x1), dot(x2, x2), dot(x3, x3)), 0.0);
    m = m * m;
    return 42.0 * dot(m * m, vec4(dot(p0, x0), dot(p1, x1), dot(p2, x2), dot(p3, x3)));
}

// Calculate edge refraction distortion (lens effect)
vec2 calculateEdgeRefraction(vec2 uv) {
    vec2 center = vec2(0.5, 0.5);
    vec2 dir = uv - center;
    float dist = length(dir);
    
    // Calculate distance to nearest edge
    float distToLeft = uv.x;
    float distToRight = 1.0 - uv.x;
    float distToTop = uv.y;
    float distToBottom = 1.0 - uv.y;
    float minDistToEdge = min(min(distToLeft, distToRight), min(distToTop, distToBottom));
    
    // Edge refraction strength - strongest near edges
    float edgeFactor = smoothstep(0.15, 0.05, minDistToEdge);
    
    // Normalize direction for refraction
    vec2 normal = normalize(dir);
    
    // Create lens-like refraction at edges (like a magnifying glass edge)
    // Light bends outward from edges, creating a curvature effect
    float refractionStrength = edgeFactor * uRefraction;
    
    // Refraction direction - bends light outward from center near edges
    vec2 refractionDir = normalize(dir);
    
    // Add chromatic aberration at edges (color separation like real glass)
    float angle = atan(dir.y, dir.x);
    float wave = sin(angle * 6.0 + dist * 20.0 - uTime * 0.5) * 0.01;
    
    // Edge refraction offset - simulates light bending around curved glass edges
    vec2 refractionOffset = refractionDir * refractionStrength * (0.02 + wave);
    
    // Add subtle noise for realistic glass imperfections
    float noiseValue = snoise(vec3(uv * 15.0, uTime * 0.3));
    vec2 noiseOffset = vec2(
        snoise(vec3(uv * 15.0 + vec2(100.0, 0.0), uTime * 0.3)),
        snoise(vec3(uv * 15.0 + vec2(0.0, 100.0), uTime * 0.3))
    ) * 0.003 * edgeFactor * uDistortion;
    
    return uv + refractionOffset + noiseOffset;
}

// Calculate reflection highlights with edge emphasis
float calculateReflection(vec2 uv, vec2 lightPos) {
    vec2 toLight = lightPos - uv;
    float distToLight = length(toLight);
    
    // Calculate edge proximity
    float distToEdge = min(
        min(uv.x, 1.0 - uv.x),
        min(uv.y, 1.0 - uv.y)
    );
    float edgeProximity = smoothstep(0.15, 0.0, distToEdge);
    
    // Primary reflection from top (main light source)
    float topReflection = smoothstep(0.95, 1.0, 1.0 - uv.y) * 0.9;
    
    // Enhanced edge reflections - light bounces more at edges
    float edgeReflection = edgeProximity * 0.6;
    
    // Specular highlight near light position
    float specular = exp(-distToLight * 8.0) * 0.6;
    
    // Secondary reflection from top-left
    vec2 topLeft = vec2(0.0, 0.0);
    float distToTopLeft = length(uv - topLeft);
    float secondaryReflection = smoothstep(0.85, 1.0, 1.0 - distToTopLeft) * 0.4;
    
    // Corner reflections (stronger at corners)
    float cornerFactor = (1.0 - min(distToEdge * 8.0, 1.0));
    float cornerReflection = cornerFactor * 0.3;
    
    // Edge highlights - light catches at edges
    float leftEdge = smoothstep(0.98, 0.92, uv.x) * (1.0 - smoothstep(0.92, 0.98, uv.x)) * 0.4;
    float rightEdge = smoothstep(0.98, 0.92, 1.0 - uv.x) * (1.0 - smoothstep(0.92, 0.98, 1.0 - uv.x)) * 0.4;
    float topEdge = smoothstep(0.98, 0.92, 1.0 - uv.y) * (1.0 - smoothstep(0.92, 0.98, 1.0 - uv.y)) * 0.5;
    
    return (topReflection + edgeReflection + specular + secondaryReflection + cornerReflection + leftEdge + rightEdge + topEdge) * uReflection;
}

// Calculate chromatic aberration at edges (color separation)
vec3 calculateChromaticAberration(vec2 uv, float edgeFactor) {
    vec2 center = vec2(0.5, 0.5);
    vec2 dir = normalize(uv - center);
    
    // Chromatic aberration - red, green, blue channels shift slightly at edges
    float aberrationStrength = edgeFactor * uRefraction * 0.5;
    vec2 redOffset = dir * aberrationStrength * 0.003;
    vec2 blueOffset = -dir * aberrationStrength * 0.003;
    
    // This creates the rainbow edge effect seen in real glass
    return vec3(
        1.0 + edgeFactor * 0.1,  // Red channel slightly boosted at edges
        1.0,                      // Green channel unchanged
        1.0 - edgeFactor * 0.05   // Blue channel slightly reduced at edges
    );
}

void main() {
    vec2 fragCoord = FlutterFragCoord().xy;
    vec2 uv = fragCoord / uSize;
    
    // Calculate edge proximity for edge effects
    float distToEdge = min(
        min(uv.x, 1.0 - uv.x),
        min(uv.y, 1.0 - uv.y)
    );
    float edgeFactor = smoothstep(0.15, 0.0, distToEdge);
    
    // Calculate edge refraction (this would ideally affect backdrop, 
    // but we'll simulate it with enhanced visual effects)
    vec2 refractedUV = calculateEdgeRefraction(uv);
    
    // Glass base tint (slight blue-white)
    vec3 glassTint = vec3(0.98, 0.99, 1.02);
    
    // Apply chromatic aberration at edges
    vec3 chromaticTint = calculateChromaticAberration(uv, edgeFactor);
    glassTint *= chromaticTint;
    
    // Calculate reflections with edge emphasis
    float reflection = calculateReflection(uv, uLightPosition.xy);
    
    // Base color from background with glass tint
    vec3 baseColor = uBackgroundColor.rgb * glassTint;
    
    // Add subtle reflection highlights (reduced intensity)
    baseColor += vec3(reflection) * 0.3; // Reduce reflection intensity
    
    // Enhanced edge glow - light diffuses at edges creating curvature illusion
    vec2 center = vec2(0.5, 0.5);
    float distFromCenter = length(uv - center);
    float edgeGlow = edgeFactor * 0.05 * uRefraction; // Reduced edge glow
    baseColor += edgeGlow * vec3(1.0, 1.0, 1.05); // Slight blue tint in glow
    
    // Inner glow effect (reduced)
    float glow = exp(-distFromCenter * 3.0) * 0.02; // Much reduced glow
    baseColor += glow;
    
    // Fresnel effect - more transparent overall
    float fresnel = mix(
        0.05, 
        0.15 + edgeFactor * 0.08, // Reduced opacity at edges
        smoothstep(0.0, 0.5, distFromCenter)
    );
    
    // Edge darkening for depth perception
    float edgeDarkening = smoothstep(0.4, 0.5, distFromCenter) * 0.05;
    
    // Final alpha with enhanced Fresnel at edges (more transparent)
    float alpha = clamp(fresnel + uOpacity * 0.5 - edgeDarkening + edgeFactor * 0.02, 0.0, 0.3);
    
    // Apply border with edge emphasis
    float borderThickness = uBorderWidth / min(uSize.x, uSize.y);
    
    float borderFactor = 0.0;
    if (distToEdge < borderThickness * 2.0) {
        float borderEdge = smoothstep(borderThickness * 2.0, 0.0, distToEdge);
        borderFactor = borderEdge;
        
        // Enhanced border at very edges (like light catching the rim)
        if (distToEdge < borderThickness) {
            borderFactor = 1.0;
        }
    }
    
    // Border color with slight chromatic shift at edges
    vec4 finalBorderColor = uBorderColor;
    if (edgeFactor > 0.5) {
        finalBorderColor.rgb *= vec3(1.05, 1.0, 0.98); // Slight warm tint
    }
    
    vec4 finalColor = mix(
        vec4(baseColor, alpha),
        finalBorderColor,
        borderFactor * 0.9
    );
    
    fragColor = finalColor;
}
