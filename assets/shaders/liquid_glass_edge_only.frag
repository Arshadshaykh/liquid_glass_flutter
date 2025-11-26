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
uniform float uEdgeWidth;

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

// Calculate edge-only refraction distortion
vec2 calculateEdgeRefraction(vec2 uv, float edgeFactor) {
    vec2 center = vec2(0.5, 0.5);
    vec2 dir = uv - center;
    float dist = length(dir);
    
    // Only apply refraction at edges
    float refractionStrength = edgeFactor * uRefraction;
    
    // Refraction direction
    vec2 refractionDir = normalize(dir);
    
    // Wave distortion only at edges
    float angle = atan(dir.y, dir.x);
    float wave = sin(angle * 6.0 + dist * 20.0 - uTime * 0.5) * 0.01;
    
    // Edge refraction offset
    vec2 refractionOffset = refractionDir * refractionStrength * (0.02 + wave);
    
    // Subtle noise only at edges
    float noiseValue = snoise(vec3(uv * 15.0, uTime * 0.3));
    vec2 noiseOffset = vec2(
        snoise(vec3(uv * 15.0 + vec2(100.0, 0.0), uTime * 0.3)),
        snoise(vec3(uv * 15.0 + vec2(0.0, 100.0), uTime * 0.3))
    ) * 0.003 * edgeFactor * uDistortion;
    
    return uv + refractionOffset + noiseOffset;
}

// Calculate edge-only reflections
float calculateEdgeReflection(vec2 uv, vec2 lightPos, float edgeFactor) {
    // Only calculate reflections at edges - center is clear
    if (edgeFactor < 0.01) {
        return 0.0;
    }
    
    vec2 toLight = lightPos - uv;
    float distToLight = length(toLight);
    
    // Primary reflection from top (main light source) - edge only
    float topReflection = smoothstep(0.95, 1.0, 1.0 - uv.y) * 0.9 * edgeFactor;
    
    // Edge reflections - light bounces more at edges
    float edgeReflection = edgeFactor * 0.8;
    
    // Specular highlight near light position (edge only)
    float specular = exp(-distToLight * 8.0) * 0.6 * edgeFactor;
    
    // Secondary reflection from top-left (edge only)
    vec2 topLeft = vec2(0.0, 0.0);
    float distToTopLeft = length(uv - topLeft);
    float secondaryReflection = smoothstep(0.85, 1.0, 1.0 - distToTopLeft) * 0.4 * edgeFactor;
    
    // Corner reflections (stronger at corners)
    float cornerFactor = (1.0 - min(edgeFactor * 8.0, 1.0));
    float cornerReflection = cornerFactor * 0.4;
    
    // Edge highlights - light catches at edges
    float distToEdge = min(
        min(uv.x, 1.0 - uv.x),
        min(uv.y, 1.0 - uv.y)
    );
    
    float leftEdge = smoothstep(0.98, 0.92, uv.x) * (1.0 - smoothstep(0.92, 0.98, uv.x)) * 0.5;
    float rightEdge = smoothstep(0.98, 0.92, 1.0 - uv.x) * (1.0 - smoothstep(0.92, 0.98, 1.0 - uv.x)) * 0.5;
    float topEdge = smoothstep(0.98, 0.92, 1.0 - uv.y) * (1.0 - smoothstep(0.92, 0.98, 1.0 - uv.y)) * 0.6;
    
    return (topReflection + edgeReflection + specular + secondaryReflection + cornerReflection + leftEdge + rightEdge + topEdge) * uReflection * edgeFactor;
}

// Calculate edge-only chromatic aberration
vec3 calculateChromaticAberration(vec2 uv, float edgeFactor) {
    if (edgeFactor < 0.01) {
        return vec3(1.0); // No aberration in center
    }
    
    vec2 center = vec2(0.5, 0.5);
    vec2 dir = normalize(uv - center);
    
    // Chromatic aberration only at edges
    float aberrationStrength = edgeFactor * uRefraction * 0.5;
    
    return vec3(
        1.0 + edgeFactor * 0.15,  // Red channel boosted at edges
        1.0,                       // Green channel unchanged
        1.0 - edgeFactor * 0.08    // Blue channel reduced at edges
    );
}

void main() {
    vec2 fragCoord = FlutterFragCoord().xy;
    vec2 uv = fragCoord / uSize;
    
    // Calculate edge proximity - stronger near edges
    float distToEdge = min(
        min(uv.x, 1.0 - uv.x),
        min(uv.y, 1.0 - uv.y)
    );
    
    // Edge factor - 0.0 in center, 1.0 at edges
    // Use uEdgeWidth to control how far from edges effects extend
    float edgeFactor = smoothstep(uEdgeWidth * 2.0, 0.0, distToEdge);
    
    // Calculate edge refraction (only at edges)
    vec2 refractedUV = calculateEdgeRefraction(uv, edgeFactor);
    
    // Glass base tint - minimal in center
    vec3 glassTint = vec3(1.0, 1.0, 1.0); // No tint in center
    
    // Apply chromatic aberration only at edges
    vec3 chromaticTint = calculateChromaticAberration(uv, edgeFactor);
    glassTint *= chromaticTint;
    
    // Calculate edge-only reflections
    float reflection = calculateEdgeReflection(uv, uLightPosition.xy, edgeFactor);
    
    // Base color - very transparent in center, slightly more visible at edges
    vec3 baseColor = uBackgroundColor.rgb * glassTint;
    
    // Add reflection highlights only at edges
    baseColor += vec3(reflection) * 0.5;
    
    // Edge glow - only at edges
    vec2 center = vec2(0.5, 0.5);
    float distFromCenter = length(uv - center);
    float edgeGlow = edgeFactor * 0.12 * uRefraction;
    baseColor += edgeGlow * vec3(1.0, 1.0, 1.05);
    
    // Fresnel effect - completely transparent in center, visible at edges
    float fresnel = mix(
        0.0,  // Completely transparent in center
        0.2 + edgeFactor * 0.15,  // More opaque at edges
        edgeFactor
    );
    
    // Final alpha - transparent center, visible only at edges
    float alpha = clamp(fresnel + edgeFactor * uOpacity, 0.0, 0.25);
    
    // Apply border with edge emphasis
    float borderThickness = uBorderWidth / min(uSize.x, uSize.y);
    
    float borderFactor = 0.0;
    if (distToEdge < borderThickness * 2.0) {
        float borderEdge = smoothstep(borderThickness * 2.0, 0.0, distToEdge);
        borderFactor = borderEdge;
        
        if (distToEdge < borderThickness) {
            borderFactor = 1.0;
        }
    }
    
    // Border color
    vec4 finalBorderColor = uBorderColor;
    if (edgeFactor > 0.5) {
        finalBorderColor.rgb *= vec3(1.05, 1.0, 0.98);
    }
    
    vec4 finalColor = mix(
        vec4(baseColor, alpha),
        finalBorderColor,
        borderFactor * 0.9
    );
    
    fragColor = finalColor;
}

