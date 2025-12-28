        #version 150

        #moj_import <minecraft:fog.glsl>
#moj_import <minecraft:globals.glsl>
#moj_import <minecraft:dynamictransforms.glsl>

        uniform sampler2D Sampler0;

        
        
        in float sphericalVertexDistance;
in float cylindricalVertexDistance;
        in float vertexDistance;
        in vec4 vertexColor;
        in vec2 texCoord0;
        in vec4 glpos;

        out vec4 fragColor;
        
        const float gamma = 0.43;

        float time() {
            return GameTime * 1200.;
        }

        float rand(vec2 p)
        {
            float t = floor(time() * 20.) / 10.;
            return fract(sin(dot(p, vec2(t * 12.9898, t * 78.233))) * 43758.5453);
        }

        float noise(vec2 uv, float blockiness)
        {   
            vec2 lv = fract(uv);
            vec2 id = floor(uv);
            
            float n1 = rand(id);
            float n2 = rand(id+vec2(1,0));
            float n3 = rand(id+vec2(0,1));
            float n4 = rand(id+vec2(1,1));
            
            vec2 u = smoothstep(0.0, 1.0 + blockiness, lv);

            return mix(mix(n1, n2, u.x), mix(n3, n4, u.x), u.y);
        }

        float fbm(vec2 uv, int count, float blockiness, float complexity)
        {
            float val = 0.0;
            float amp = 0.5;
            
            while(count != 0)
            {
            	val += amp * noise(uv, blockiness);
                amp *= 0.5;
                uv *= complexity;    
                count--;
            }
            
            return val;
        }
        
        bool isScoreboardNumber(vec4 color) {
            return color.r == 0.988235294 && color.g == 0.329411765 && color.b == 0.329411765 && color.a == 1.0;
        }
        
        vec3 fromLinear(vec3 linearRGB)
        {
            bvec3 cutoff = lessThan(linearRGB, vec3(0.0031308));
            vec3 higher = vec3(1.055) * pow(linearRGB, vec3(1.0 / 2.4)) - vec3(0.055);
            vec3 lower = linearRGB * vec3(12.92);

            return mix(higher, lower, cutoff);
        }

        vec3 toLinear(vec3 sRGB)
        {
            bvec3 cutoff = lessThan(sRGB, vec3(0.04045));
            vec3 higher = pow((sRGB + vec3(0.055)) / vec3(1.055), vec3(2.4));
            vec3 lower = sRGB / vec3(12.92);

            return mix(higher, lower, cutoff);
        }

        vec3 markMix(vec3 color1, vec3 color2, float x) {
            vec3 outColor = mix(color1, color2, x);

            float brightness1 = pow(color1.r + color1.g + color1.b, gamma);
            float brightness2 = pow(color2.r + color2.g + color2.b, gamma);
            
            float brightness = mix(brightness1, brightness2, x);
            float intensity = pow(brightness, 1.0 / gamma);
            
            float factor = intensity / (outColor.r + outColor.g + outColor.b);
            
            return fromLinear(outColor * factor);
        }
        
        // <BEGIN MIT LICENSE>
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.

const float acidColorScale = 2.0;
const float acidLineScale = 20.0;

// https://iquilezles.org/articles/palettes/
vec3 acid_palette( in float t, in vec3 a, in vec3 b, in vec3 c, in vec3 d )
{
    return a + b*cos( 6.283185*(c*t+d) );
}


// https://www.shadertoy.com/view/XdXGW8
vec2 acid_grad( ivec2 z )
{
    int n = z.x+z.y*11111;

    n = (n<<13)^n;
    n = (n*(n*n*15731+789221)+1376312589)>>16;

    n &= 7;
    vec2 gr = vec2(n&1,n>>1)*2.0-1.0;
    return ( n>=6 ) ? vec2(0.0,gr.x) : 
           ( n>=4 ) ? vec2(gr.x,0.0) :
                              gr;                   
}

float acid_noise( in vec2 p )
{
    ivec2 i = ivec2(floor( p ));
     vec2 f =       fract( p );
	
	vec2 u = f*f*(3.0-2.0*f);

    return mix( mix( dot( acid_grad( i+ivec2(0,0) ), f-vec2(0.0,0.0) ), 
                     dot( acid_grad( i+ivec2(1,0) ), f-vec2(1.0,0.0) ), u.x),
                mix( dot( acid_grad( i+ivec2(0,1) ), f-vec2(0.0,1.0) ), 
                     dot( acid_grad( i+ivec2(1,1) ), f-vec2(1.0,1.0) ), u.x), u.y) * 0.6 + 0.3;
}
// </END MIT LICENSE>// <BEGIN MIT LICENSE>
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.

const int binxs_stripesNumOctaves = 5;

float binxs_stripes_colormap_intensity(float x) {
    return smoothstep(0.0, 1.0, x) * 1.5;
}

vec4 binxs_stripes_colormap(float x) {
    float intensity = binxs_stripes_colormap_intensity(x);
    return vec4(intensity, intensity, intensity, 1.0);
}

vec2 binxs_stripes_grad(ivec2 z)
{
    int n = z.x+z.y*11111;
    n = (n<<13)^n;
    n = (n*(n*n*15731+789221)+1376312589)>>16;
    n &= 7;
    vec2 gr = vec2(n&1,n>>1)*2.0-1.0;
    return ( n>=6 ) ? vec2(0.0,gr.x) : 
           ( n>=4 ) ? vec2(gr.x,0.0) :
                              gr;                   
}

float binxs_stripes_noise(in vec2 p)
{
    ivec2 i = ivec2(floor(p));
    vec2 f = fract(p);
    
    vec2 u = f*f*(3.0-2.0*f);

    return mix(mix(dot(binxs_stripes_grad(i+ivec2(0,0)), f-vec2(0.0,0.0)), 
                   dot(binxs_stripes_grad(i+ivec2(1,0)), f-vec2(1.0,0.0)), u.x),
              mix(dot(binxs_stripes_grad(i+ivec2(0,1)), f-vec2(0.0,1.0)), 
                   dot(binxs_stripes_grad(i+ivec2(1,1)), f-vec2(1.0,1.0)), u.x), u.y) * 0.6 + 0.3;
}

float binxs_stripes_fbm(in vec2 x)
{    
    float G1 = exp2(-1.0);
    float G2 = exp2(-1.0);
    float f = 1.0;
    float a = 0.5;
    float b = 0.0625;
    float t = 0.0;
    
    float time = time() * 0.7;
    vec2 flow = vec2(sin(time * 0.3) * 0.2, -time);
    
    for(int i=0; i<binxs_stripesNumOctaves; i++)
    {
        vec2 offset = flow * float(binxs_stripesNumOctaves - i) / float(binxs_stripesNumOctaves);
        offset.x += sin(time * 0.8 + float(i) * 1.5) * 0.3;
        offset.x += cos(time * 1.2 + float(i) * 0.7) * 0.2;
        offset.y += sin(time * 0.6 + float(i) * 2.0) * 0.1;
        
        t += a*binxs_stripes_noise(f*x + offset);
        t += b*binxs_stripes_noise(1.5*f*x + offset * 0.5);
        f *= 2.5;
        a *= G1;
        b *= G2;
    }
    return t;
}

float binxs_stripes_pattern(in vec2 p)
{
    float distortion = binxs_stripes_fbm(p * 0.5) * 2.0;
    return binxs_stripes_fbm(p + distortion);
}
// </END MIT LICENSE> 
// <BEGIN MIT LICENSE>
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.
// </END MIT LICENSE>

vec3 black_friday_hsv2rgb(vec3 c) {
    vec4 K = vec4(1.0, 2.0/3.0, 1.0/3.0, 3.0);
    vec3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
    return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
} // <BEGIN MIT LICENSE>
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.
// </END MIT LICENSE>

mat2 borealis_mm2(in float a) {
    float c = cos(a), s = sin(a);
    return mat2(c, s, -s, c);
}

mat2 borealis_m2 = mat2(0.95534, 0.29552, -0.29552, 0.95534);

float borealis_tri(in float x) {
    return clamp(abs(fract(x) - 0.5), 0.01, 0.49);
}

vec2 borealis_tri2(in vec2 p) {
    return vec2(borealis_tri(p.x) + borealis_tri(p.y), borealis_tri(p.y + borealis_tri(p.x)));
}

float borealis_triNoise2d(in vec2 p, float spd) {
    float z = 1.8;
    float z2 = 2.5;
    float rz = 0.0;
    
    float flowTime = time() * 0.8;
    p += vec2(sin(flowTime + p.y * 0.1) * 0.3, cos(flowTime + p.x * 0.1) * 0.2);
    
    p *= borealis_mm2(p.x * 0.06);
    vec2 bp = p;
    
    for (float i = 0.0; i < 5.0; i++) {
        vec2 dg = borealis_tri2(bp * 1.85) * 0.75;
        dg *= borealis_mm2(time() * spd);
        p -= dg / z2;

        bp *= 1.3;
        z2 *= 0.45;
        z *= 0.42;
        p *= 1.21 + (rz - 1.0) * 0.02;
        
        rz += borealis_tri(p.x + borealis_tri(p.y)) * z;
        p *= -borealis_m2;
    }
    return clamp(1.0 / pow(rz * 29.0, 1.3), 0.0, 0.55);
}

float borealis_hash21(in vec2 n) {
    return fract(sin(dot(n, vec2(12.9898, 4.1414))) * 43758.5453);
}

vec4 borealis_aurora(vec3 ro, vec3 rd) {
    vec4 col = vec4(0);
    vec4 avgCol = vec4(0);
    
    for (float i = 0.0; i < 50.0; i++) {
        float of = 0.006 * borealis_hash21(gl_FragCoord.xy) * smoothstep(0.0, 15.0, i);
        float pt = ((0.6 + pow(i, 1.2) * 0.003) - ro.y) / (rd.y * 1.6 + 0.35);
        pt -= of;
        vec3 bpos = ro + pt * rd;
        vec2 p = bpos.zx * 0.7;
        float rzt = borealis_triNoise2d(p, 1.2);
        vec4 col2 = vec4(0, 0, 0, rzt);
        
        float timeOffset = time() * 4.0;
        vec3 auroraColors = vec3(
            sin(timeOffset + i * 0.25) * 0.2 + 0.3,
            sin(timeOffset + i * 0.25 + 2.0) * 0.4 + 0.6,
            sin(timeOffset + i * 0.25 + 4.0) * 0.3 + 0.5
        );
        col2.rgb = auroraColors * rzt;
        avgCol = mix(avgCol, col2, 0.5);
        col += avgCol * exp2(-i * 0.050 - 2.0) * smoothstep(0.0, 7.0, i);
    }
    
    col *= clamp(rd.y * 10.0 + 0.7, 0.0, 1.0);
    
    float intensity = length(col.rgb);
    if (intensity > 1.2) {
        col.rgb = col.rgb * (1.2 + (intensity - 1.2) * 0.3) / intensity;
    }
    
    return col * 1.8;
}

vec3 borealis_nmzHash33(vec3 q) {
    uvec3 p = uvec3(ivec3(q));
    p = p * uvec3(374761393U, 1103515245U, 668265263U) + p.zxy + p.yzx;
    p = p.yzx * (p.zxy ^ (p >> 3U));
    return vec3(p ^ (p >> 16U)) * (1.0 / vec3(0xffffffffU));
}

vec3 borealis_stars(in vec3 p) {
    vec3 c = vec3(0.0);
    float res = ScreenSize.x * 0.5;
    
    for (float i = 0.0; i < 4.0; i++) {
        vec3 q = fract(p * (0.12 * res)) - 0.5;
        vec3 id = floor(p * (0.12 * res));
        vec2 rn = borealis_nmzHash33(id).xy;
        float c2 = 1.0 - smoothstep(0.0, 0.4, length(q));
        c2 *= step(rn.x, 0.002 + i * i * 0.003);
        float twinkle = sin(time() * 2.0 + rn.x * 15.0) * 0.2 + 0.8;
        vec3 starColor = mix(vec3(1.0, 1.0, 0.8), vec3(0.8, 0.9, 1.0), rn.y);
        c += c2 * starColor * twinkle * 0.8;
        p *= 1.3;
    }
    return c * c * 1.2;
}

vec3 borealis_midnight_hsv2rgb(vec3 c) {
    vec4 K = vec4(1.0, 2.0/3.0, 1.0/3.0, 3.0);
    vec3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
    return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
} // <BEGIN MIT LICENSE>
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.

const int case_topNumOctaves = 5;

float case_top_colormap_red(float x) {
    if (x < 0.2) {
        return mix(0.5, 1.0, x * 5.0);
    } else if (x < 0.4) {
        return 1.0;
    } else if (x < 0.6) {
        return 1.0;
    } else {
        return 1.0;
    }
}

float case_top_colormap_green(float x) {
    if (x < 0.2) {
        return 0.0;
    } else if (x < 0.4) {
        return mix(0.0, 0.5, (x - 0.2) * 5.0);
    } else if (x < 0.6) {
        return mix(0.5, 1.0, (x - 0.4) * 5.0);
    } else {
        return 1.0;
    }
}

float case_top_colormap_blue(float x) {
    if (x < 0.2) {
        return 0.0;
    } else if (x < 0.4) {
        return 0.0;
    } else if (x < 0.6) {
        return 0.0;
    } else {
        return mix(0.0, 1.0, (x - 0.6) * 2.5);
    }
}

vec4 case_top_colormap(float x) {
    return vec4(case_top_colormap_red(x), case_top_colormap_green(x), case_top_colormap_blue(x), 1.0);
}

vec2 case_top_grad(ivec2 z)
{
    int n = z.x+z.y*11111;
    n = (n<<13)^n;
    n = (n*(n*n*15731+789221)+1376312589)>>16;
    n &= 7;
    vec2 gr = vec2(n&1,n>>1)*2.0-1.0;
    return ( n>=6 ) ? vec2(0.0,gr.x) : 
           ( n>=4 ) ? vec2(gr.x,0.0) :
                              gr;                   
}

float case_top_noise(in vec2 p)
{
    ivec2 i = ivec2(floor(p));
    vec2 f = fract(p);
    
    vec2 u = f*f*(3.0-2.0*f);

    return mix(mix(dot(case_top_grad(i+ivec2(0,0)), f-vec2(0.0,0.0)), 
                   dot(case_top_grad(i+ivec2(1,0)), f-vec2(1.0,0.0)), u.x),
              mix(dot(case_top_grad(i+ivec2(0,1)), f-vec2(0.0,1.0)), 
                   dot(case_top_grad(i+ivec2(1,1)), f-vec2(1.0,1.0)), u.x), u.y) * 0.6 + 0.3;
}

float case_top_fbm(in vec2 x)
{    
    float G1 = exp2(-1.0);
    float G2 = exp2(-1.0);
    float f = 1.0;
    float a = 0.5;
    float b = 0.0625;
    float t = 0.0;
    
    float time = time() * 0.5;
    vec2 flow = vec2(0.0, -time);
    
    for(int i=0; i<case_topNumOctaves; i++)
    {
        vec2 offset = flow * float(case_topNumOctaves - i) / float(case_topNumOctaves);
        offset.x += sin(time * 0.5 + float(i)) * 0.5;
        
        t += a*case_top_noise(f*x + offset);
        t += b*case_top_noise(1.5*f*x + offset * 0.5);
        f *= 2.5;
        a *= G1;
        b *= G2;
    }
    return t;
}

float case_top_pattern(in vec2 p)
{
    float distortion = case_top_fbm(p * 0.5) * 2.0;
    return case_top_fbm(p + distortion);
}
// </END MIT LICENSE> // <BEGIN MIT LICENSE>
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.

float festive_flicker_hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

vec3 festive_flicker_pattern(vec2 p) {
    vec3 col = vec3(0.0);
    
    float scale1 = 3.0;
    vec2 q1 = fract(p * scale1) - 0.5;
    vec2 id1 = floor(p * scale1);
    float dist1 = length(q1);
    float light1 = 1.0 - smoothstep(0.0, 0.65, dist1);
    float lightHash1 = festive_flicker_hash(id1);
    
    float t = time() * 1.5;
    float colorPhase1 = lightHash1 * 6.28318 + t;
    vec3 lightColor1;
    float colorCycle1 = mod(colorPhase1, 3.0);
    
    if (colorCycle1 < 1.0) {
        lightColor1 = mix(vec3(1.0, 0.0, 0.0), vec3(0.0, 1.0, 0.0), fract(colorCycle1));
    } else if (colorCycle1 < 2.0) {
        lightColor1 = mix(vec3(0.0, 1.0, 0.0), vec3(0.0, 0.0, 1.0), fract(colorCycle1));
    } else {
        lightColor1 = mix(vec3(0.0, 0.0, 1.0), vec3(1.0, 0.0, 0.0), fract(colorCycle1));
    }
    
    col += lightColor1 * light1 * 1.0;
    
    float scale2 = 3.0;
    vec2 q2 = fract(p * scale2 + 0.5) - 0.5;
    vec2 id2 = floor(p * scale2 + 0.5);
    float dist2 = length(q2);
    float light2 = 1.0 - smoothstep(0.0, 0.65, dist2);
    float lightHash2 = festive_flicker_hash(id2);
    
    float colorPhase2 = lightHash2 * 6.28318 + t;
    vec3 lightColor2;
    float colorCycle2 = mod(colorPhase2, 3.0);
    
    if (colorCycle2 < 1.0) {
        lightColor2 = mix(vec3(1.0, 0.0, 0.0), vec3(0.0, 1.0, 0.0), fract(colorCycle2));
    } else if (colorCycle2 < 2.0) {
        lightColor2 = mix(vec3(0.0, 1.0, 0.0), vec3(0.0, 0.0, 1.0), fract(colorCycle2));
    } else {
        lightColor2 = mix(vec3(0.0, 0.0, 1.0), vec3(1.0, 0.0, 0.0), fract(colorCycle2));
    }
    
    col += lightColor2 * light2 * 1.0;
    
    float scale3 = 4.5;
    vec2 q3 = fract(p * scale3) - 0.5;
    vec2 id3 = floor(p * scale3);
    float dist3 = length(q3);
    float light3 = 1.0 - smoothstep(0.0, 0.6, dist3);
    float lightHash3 = festive_flicker_hash(id3);
    
    float colorPhase3 = lightHash3 * 6.28318 + t;
    vec3 lightColor3;
    float colorCycle3 = mod(colorPhase3, 3.0);
    
    if (colorCycle3 < 1.0) {
        lightColor3 = mix(vec3(1.0, 0.0, 0.0), vec3(0.0, 1.0, 0.0), fract(colorCycle3));
    } else if (colorCycle3 < 2.0) {
        lightColor3 = mix(vec3(0.0, 1.0, 0.0), vec3(0.0, 0.0, 1.0), fract(colorCycle3));
    } else {
        lightColor3 = mix(vec3(0.0, 0.0, 1.0), vec3(1.0, 0.0, 0.0), fract(colorCycle3));
    }
    
    col += lightColor3 * light3 * 0.6;
    
    float scale4 = 4.2;
    vec2 q4 = fract(p * scale4 + vec2(0.25, 0.75)) - 0.5;
    vec2 id4 = floor(p * scale4 + vec2(0.25, 0.75));
    float dist4 = length(q4);
    float light4 = 1.0 - smoothstep(0.0, 0.55, dist4);
    float lightHash4 = festive_flicker_hash(id4);
    
    float colorPhase4 = lightHash4 * 6.28318 + t;
    vec3 lightColor4;
    float colorCycle4 = mod(colorPhase4, 3.0);
    
    if (colorCycle4 < 1.0) {
        lightColor4 = mix(vec3(1.0, 0.0, 0.0), vec3(0.0, 1.0, 0.0), fract(colorCycle4));
    } else if (colorCycle4 < 2.0) {
        lightColor4 = mix(vec3(0.0, 1.0, 0.0), vec3(0.0, 0.0, 1.0), fract(colorCycle4));
    } else {
        lightColor4 = mix(vec3(0.0, 0.0, 1.0), vec3(1.0, 0.0, 0.0), fract(colorCycle4));
    }
    
    col += lightColor4 * light4 * 0.5;
    
    float scale5 = 7.0;
    vec2 q5 = fract(p * scale5) - 0.5;
    vec2 id5 = floor(p * scale5);
    float dist5 = length(q5);
    float light5 = 1.0 - smoothstep(0.0, 0.55, dist5);
    float lightHash5 = festive_flicker_hash(id5);
    
    float colorPhase5 = lightHash5 * 6.28318 + t;
    vec3 lightColor5;
    float colorCycle5 = mod(colorPhase5, 3.0);
    
    if (colorCycle5 < 1.0) {
        lightColor5 = mix(vec3(1.0, 0.0, 0.0), vec3(0.0, 1.0, 0.0), fract(colorCycle5));
    } else if (colorCycle5 < 2.0) {
        lightColor5 = mix(vec3(0.0, 1.0, 0.0), vec3(0.0, 0.0, 1.0), fract(colorCycle5));
    } else {
        lightColor5 = mix(vec3(0.0, 0.0, 1.0), vec3(1.0, 0.0, 0.0), fract(colorCycle5));
    }
    
    col += lightColor5 * light5 * 0.4;
    
    col += vec3(0.08, 0.08, 0.12);
    
    return col;
}
// </END MIT LICENSE>
// <BEGIN MIT LICENSE>
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.

const int flickering_flameNumOctaves = 5;

float flickering_flame_colormap_red(float x) {
    if (x < 0.2) {
        return mix(0.5, 1.0, x * 5.0);
    } else if (x < 0.4) {
        return 1.0;
    } else if (x < 0.6) {
        return 1.0;
    } else {
        return 1.0;
    }
}

float flickering_flame_colormap_green(float x) {
    if (x < 0.2) {
        return 0.0;
    } else if (x < 0.4) {
        return mix(0.0, 0.5, (x - 0.2) * 5.0);
    } else if (x < 0.6) {
        return mix(0.5, 1.0, (x - 0.4) * 5.0);
    } else {
        return 1.0;
    }
}

float flickering_flame_colormap_blue(float x) {
    if (x < 0.2) {
        return 0.0;
    } else if (x < 0.4) {
        return 0.0;
    } else if (x < 0.6) {
        return 0.0;
    } else {
        return mix(0.0, 1.0, (x - 0.6) * 2.5);
    }
}

vec4 flickering_flame_colormap(float x) {
    return vec4(flickering_flame_colormap_red(x), flickering_flame_colormap_green(x), flickering_flame_colormap_blue(x), 1.0);
}

vec2 flickering_flame_grad(ivec2 z)
{
    int n = z.x+z.y*11111;
    n = (n<<13)^n;
    n = (n*(n*n*15731+789221)+1376312589)>>16;
    n &= 7;
    vec2 gr = vec2(n&1,n>>1)*2.0-1.0;
    return ( n>=6 ) ? vec2(0.0,gr.x) : 
           ( n>=4 ) ? vec2(gr.x,0.0) :
                              gr;                   
}

float flickering_flame_noise(in vec2 p)
{
    ivec2 i = ivec2(floor(p));
    vec2 f = fract(p);
    
    vec2 u = f*f*(3.0-2.0*f);

    return mix(mix(dot(flickering_flame_grad(i+ivec2(0,0)), f-vec2(0.0,0.0)), 
                   dot(flickering_flame_grad(i+ivec2(1,0)), f-vec2(1.0,0.0)), u.x),
              mix(dot(flickering_flame_grad(i+ivec2(0,1)), f-vec2(0.0,1.0)), 
                   dot(flickering_flame_grad(i+ivec2(1,1)), f-vec2(1.0,1.0)), u.x), u.y) * 0.6 + 0.3;
}

float flickering_flame_fbm(in vec2 x)
{    
    float G1 = exp2(-1.0);
    float G2 = exp2(-1.0);
    float f = 1.0;
    float a = 0.5;
    float b = 0.0625;
    float t = 0.0;
    
    float time = time() * 0.5;
    vec2 flow = vec2(0.0, -time);
    
    for(int i=0; i<flickering_flameNumOctaves; i++)
    {
        vec2 offset = flow * float(flickering_flameNumOctaves - i) / float(flickering_flameNumOctaves);
        offset.x += sin(time * 0.5 + float(i)) * 0.5;
        
        t += a*flickering_flame_noise(f*x + offset);
        t += b*flickering_flame_noise(1.5*f*x + offset * 0.5);
        f *= 2.5;
        a *= G1;
        b *= G2;
    }
    return t;
}

float flickering_flame_pattern(in vec2 p)
{
    float distortion = flickering_flame_fbm(p * 0.5) * 2.0;
    return flickering_flame_fbm(p + distortion);
}
// </END MIT LICENSE> // <BEGIN MIT LICENSE>
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.
const int hauntedWavesNumOctaves = 4;

// https://github.com/kbinani/colormap-shaders/blob/master/shaders/glsl/transform_carnation.frag
float haunted_waves_colormap_f(float x) {
    return ((-9.93427e0 * x + 1.56301e1) * x + 2.44663e2 * x) / 255.0;
}

float haunted_waves_colormap_blue(float x) {
    if (x < 0.0) {
        return 11.0 / 255.0;
    } else if (x < 0.16531216481302) {
        return (((-1635.0 * x) + 1789.0) * x + 3.938) / 255.0;
    } else if (x < 0.50663669203696) {
        return 1.0;
    } else if (x < 0.67502056695956) {
        return ((((1.28932e3 * x) - 7.74147e2) * x - 9.47634e2) * x + 7.65071e2) / 255.0;
    } else if (x < 1.0) {
        return haunted_waves_colormap_f(x);
    } else {
        return 251.0 / 255.0;
    }
}

float haunted_waves_colormap_green(float x) {
    if (x < 0.0) {
        return 0.0;
    } else if (x < 0.33807590140751) {
        return haunted_waves_colormap_f(x);
    } else if (x < 0.50663669203696) {
        return (((-5.83014e2 * x - 8.38523e2) * x + 2.03823e3) * x - 4.86592e2) / 255.0;
    } else if (x < 0.84702285244773) {
        return 1.0;
    } else if (x < 1.0) {
        return (((-5.03306e2 * x + 2.95545e3) * x - 4.19210e3) * x + 1.99128e3) / 255.0;
    } else {
        return 251.0 / 255.0;
    }
}

float haunted_waves_colormap_red(float x) {
    if (x < 0.16531216481302) {
        return 1.0;
    } else if (x < 0.33807590140751) {
        return (((-5.15164e3 * x + 5.30564e3) * x - 2.65098e3) * x + 5.70771e2) / 255.0;
    } else if (x < 0.67502056695956) {
        return haunted_waves_colormap_f(x);
    } else if (x < 0.84702285244773) {
        return (((3.34136e3 * x - 9.01976e3) * x + 8.39740e3) * x - 2.41682e3) / 255.0;
    } else {
        return 1.0;
    }
}

vec4 haunted_waves_colormap(float x) {
    return vec4(haunted_waves_colormap_red(x), haunted_waves_colormap_green(x), haunted_waves_colormap_blue(x), 1.0);
}

// https://www.shadertoy.com/view/XdXGW8
vec2 haunted_waves_grad( ivec2 z )
{
    int n = z.x+z.y*11111;

    n = (n<<13)^n;
    n = (n*(n*n*15731+789221)+1376312589)>>16;

    n &= 7;
    vec2 gr = vec2(n&1,n>>1)*2.0-1.0;
    return ( n>=6 ) ? vec2(0.0,gr.x) : 
           ( n>=4 ) ? vec2(gr.x,0.0) :
                              gr;                   
}

float haunted_waves_noise( in vec2 p )
{
    ivec2 i = ivec2(floor( p ));
     vec2 f =       fract( p );
	
	vec2 u = f*f*(3.0-2.0*f);

    return mix( mix( dot( haunted_waves_grad( i+ivec2(0,0) ), f-vec2(0.0,0.0) ), 
                     dot( haunted_waves_grad( i+ivec2(1,0) ), f-vec2(1.0,0.0) ), u.x),
                mix( dot( haunted_waves_grad( i+ivec2(0,1) ), f-vec2(0.0,1.0) ), 
                     dot( haunted_waves_grad( i+ivec2(1,1) ), f-vec2(1.0,1.0) ), u.x), u.y) * 0.6 + 0.3;
}

// https://iquilezles.org/articles/fbm
float haunted_waves_fbm( in vec2 x )
{    
    float G1 = exp2(-1.0);
    float G2 = exp2(-1.0);
    float f = 1.0;
    float a = 0.5;
    float b = 0.0625;
    float t = 0.0;
    for( int i=0; i<hauntedWavesNumOctaves; i++ )
    {
        t += a*haunted_waves_noise(f*x + (0.4 * time() + 0.3 * sin(time() * 0.1 * float(hauntedWavesNumOctaves))) * (float(hauntedWavesNumOctaves - i) / float(hauntedWavesNumOctaves)));
        t += b*haunted_waves_noise(1.5*f*x);
        f *= 2.5;
        a *= G1;
        b *= G2;
    }
    return t;
}

// https://iquilezles.org/articles/warp
float haunted_waves_pattern( in vec2 p )
{
	return haunted_waves_fbm(p + haunted_waves_fbm(p + haunted_waves_fbm(p)));
}
// </END MIT LICENSE>// <BEGIN MIT LICENSE>
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.
// </END MIT LICENSE>

vec3 iris_divine_hsv2rgb(vec3 c) {
    vec4 K = vec4(1.0, 2.0/3.0, 1.0/3.0, 3.0);
    vec3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
    return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
} // <BEGIN MIT LICENSE>
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.
// </END MIT LICENSE>

vec3 hsv2rgb(vec3 c) {
    vec4 K = vec4(1.0, 2.0/3.0, 1.0/3.0, 3.0);
    vec3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
    return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
} // <BEGIN MIT LICENSE>
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.
// Remap function to perform an affine transformation on a float
float lovestruck_waves_remap(float x, float a, float b, float c, float d)
{
    return (((x - a) / (b - a)) * (d - c)) + c;
}

// Hash functions by Dave_Hoskins
float lovestruck_waves_hash12(vec2 p)
{
	uvec2 q = uvec2(ivec2(p)) * uvec2(1597334673U, 3812015801U);
	uint n = (q.x ^ q.y) * 1597334673U;
	return float(n) * (1.0 / float(0xffffffffU));
}

vec2 lovestruck_waves_hash22(vec2 p)
{
	uvec2 q = uvec2(ivec2(p))*uvec2(1597334673U, 3812015801U);
	q = (q.x ^ q.y) * uvec2(1597334673U, 3812015801U);
	return vec2(q) * (1.0 / float(0xffffffffU));
}

float lovestruck_waves_perlin (vec2 uv) {
    vec2 id = floor(uv);
    vec2 gv = fract(uv);

    // Four corners in 2D of a tile
    float a = lovestruck_waves_hash12(id);
    float b = lovestruck_waves_hash12(id + vec2(1.0, 0.0));
    float c = lovestruck_waves_hash12(id + vec2(0.0, 1.0));
    float d = lovestruck_waves_hash12(id + vec2(1.0, 1.0));

    vec2 u = gv * gv * (3.0 - 2.0 * gv);

    return mix(a, b, u.x) +
            (c - a)* u.y * (1.0 - u.x) +
            (d - b) * u.x * u.y;
}

vec2 lovestruck_waves_curl (vec2 uv)
{
    vec2 eps = vec2(0., 1.);

    float n1, n2, a, b;
    n1 = lovestruck_waves_perlin(uv+eps);
    n2 = lovestruck_waves_perlin(uv-eps);
    a = (n1-n2)/(2.*eps.y); // ∂x1/∂y

    n1 = lovestruck_waves_perlin(uv+eps.yx);
    n2 = lovestruck_waves_perlin(uv-eps.yx);
    b = (n1-n2)/(2.*eps.y); // ∂y1/∂x

    return vec2(a, -b);
}


float lovestruck_waves_worley(vec2 uv, float freq, float t)
{
    uv *= freq;
    uv += t;

    vec2 id = floor(uv);
    vec2 gv = fract(uv);

    float minDist = 100.;
    for (float y = -1.; y <= 1.; ++y)
    {
        for(float x = -1.; x <= 1.; ++x)
        {
            vec2 offset = vec2(x, y);
            vec2 h = lovestruck_waves_hash22(id + offset) * .8 + .1; // .1 - .9
    		h += offset;
            vec2 d = gv - h;
           	minDist = min(minDist, dot(d, d));
        }
    }

    return minDist + .4;
}

// Worley noise fbm using uvs offset by curl noise
vec3 lovestruck_waves_fbmCurlWorley(vec2 uv, float freq, float t)
{
    float worley1 = 1. - lovestruck_waves_worley(uv, freq * 2., t * 2.);
    float worley2 = 1. - lovestruck_waves_worley(uv, freq * 4., t * 4.);
    float worley3 = 1. - lovestruck_waves_worley(uv, freq * 8., t * 8.);
    float worley4 = 1. - lovestruck_waves_worley(uv, freq * 16., t * 16.);

    float fbm1 = worley1 * .625 + worley2 * .25 + worley3 * .125;
    float fbm2 = worley2 * .625 + worley3 * .25 + worley4 * .125;
    float fbm3 = worley3 * .75 + worley4 * .25;
    return vec3(fbm1, fbm2, fbm3);
}

float lovestruck_waves_pattern(in vec2 uv)
{
    uv += lovestruck_waves_curl(uv * 7.); // offset uvs for advection

    float t = time() * .3;

    vec3 curlWorleyFbm = lovestruck_waves_fbmCurlWorley(uv, 4., t);
    float curlWorley = curlWorleyFbm.r * .625 + curlWorleyFbm.g * .25 +
        curlWorleyFbm.b * .125;

    return curlWorley;
}

vec4 lovestruck_waves_colormap(float x, in vec2 uv)
{
    float t = time() * .3;

    vec3 col = vec3(0.);
    col += lovestruck_waves_remap(x, 0., 1., .25, 1.);
    col = mix(sin(t * 3.0 + uv.xyx + vec3(0, 2, 4)), cos(t * 3.0 + uv.yxy + vec3(4, 2, 0)), col.x * col.x) * 0.5 + 0.5;

    return vec4(pow(col, vec3(0.625)), 1.0);
}
// </END MIT LICENSE>// <BEGIN MIT LICENSE>
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.

float noxs_veil_hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noxs_veil_noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);

    float a = noxs_veil_hash(i);
    float b = noxs_veil_hash(i + vec2(1.0, 0.0));
    float c = noxs_veil_hash(i + vec2(0.0, 1.0));
    float d = noxs_veil_hash(i + vec2(1.0, 1.0));

    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(a, b, u.x) +
           (c - a) * u.y * (1.0 - u.x) +
           (d - b) * u.x * u.y;
}

float noxs_veil_fbm(vec2 uv) {
    float total = 0.0;
    float amplitude = 0.5;
    for (int i = 0; i < 4; i++) {
        total += noxs_veil_noise(uv) * amplitude;
        uv *= 1.5;
        amplitude *= 0.5;
    }
    return total;
}

float noxs_veil_colormap_red(float x) {
    return x * 0.4 + x * 0.8 + x * 0.2;
}

float noxs_veil_colormap_green(float x) {
    return x * 0.1 + x * 0.3 + x * 0.6;
}

float noxs_veil_colormap_blue(float x) {
    return x * 0.7 + x * 0.6 + x * 1.0;
}

vec4 noxs_veil_colormap(float x) {
    return vec4(noxs_veil_colormap_red(x), noxs_veil_colormap_green(x), noxs_veil_colormap_blue(x), 1.0);
}

// Main pattern
vec3 noxs_veil_pattern(vec2 p) {
    float t = time() * 1.1;
    vec2 q = p * 5.0;

    // Add flow
    q.x += sin(q.y * 2.0 + t) * 0.2;
    q.y += cos(q.x * 2.0 + t) * 0.2;

    float n1 = noxs_veil_fbm(q + t);
    float n2 = noxs_veil_fbm(q * 1.5 - t * 0.5);
    float n3 = noxs_veil_fbm(q * 3.0 + vec2(t * 0.25, -t * 0.25));

    vec3 col = vec3(0.0);
    col += n1 * vec3(0.4, 0.1, 0.7);
    col += n2 * vec3(0.8, 0.3, 0.6);
    col += n3 * vec3(0.2, 0.6, 1.0);

    col = pow(col, vec3(1.3));

    float star = fract(sin(dot(p * 12.5, vec2(12.9898, 78.233))) * 43758.5453);
    star = smoothstep(0.95, 1.0, star) * 0.2;

    return col + vec3(star);
}
// </END MIT LICENSE> // <BEGIN MIT LICENSE>
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.
const int pinkFractalNumOctaves = 4;

// https://github.com/kbinani/colormap-shaders/blob/master/shaders/glsl/transform_rose.frag
float pink_fractal_colormap_red(float x) {
    if (x < 0.0) {
        return 54.0 / 255.0;
    } else if (x < 20049.0 / 82979.0) {
        return (829.79 * x + 54.51) / 255.0;
    } else {
        return 1.0;
    }
}

float pink_fractal_colormap_green(float x) {
    if (x < 20049.0 / 82979.0) {
        return 0.0;
    } else if (x < 327013.0 / 810990.0) {
        return (8546482679670.0 / 10875673217.0 * x - 2064961390770.0 / 10875673217.0) / 255.0;
    } else if (x <= 1.0) {
        return (103806720.0 / 483977.0 * x + 19607415.0 / 483977.0) / 255.0;
    } else {
        return 1.0;
    }
}

float pink_fractal_colormap_blue(float x) {
    if (x < 0.0) {
        return 54.0 / 255.0;
    } else if (x < 7249.0 / 82979.0) {
        return (829.79 * x + 54.51) / 255.0;
    } else if (x < 20049.0 / 82979.0) {
        return 127.0 / 255.0;
    } else if (x < 327013.0 / 810990.0) {
        return (792.02249341361393720147485376583 * x - 64.364790735602331034989206222672) / 255.0;
    } else {
        return 1.0;
    }
}

vec4 pink_fractal_colormap(float x) {
    return vec4(pink_fractal_colormap_red(x), pink_fractal_colormap_green(x), pink_fractal_colormap_blue(x), 1.0);
}

// https://www.shadertoy.com/view/XdXGW8
vec2 pink_fractal_grad( ivec2 z )
{
    int n = z.x+z.y*11111;

    n = (n<<13)^n;
    n = (n*(n*n*15731+789221)+1376312589)>>16;

    n &= 7;
    vec2 gr = vec2(n&1,n>>1)*2.0-1.0;
    return ( n>=6 ) ? vec2(0.0,gr.x) : 
           ( n>=4 ) ? vec2(gr.x,0.0) :
                              gr;                   
}

float pink_fractal_noise( in vec2 p )
{
    ivec2 i = ivec2(floor( p ));
     vec2 f =       fract( p );
	
	vec2 u = f*f*(3.0-2.0*f);

    return mix( mix( dot( pink_fractal_grad( i+ivec2(0,0) ), f-vec2(0.0,0.0) ), 
                     dot( pink_fractal_grad( i+ivec2(1,0) ), f-vec2(1.0,0.0) ), u.x),
                mix( dot( pink_fractal_grad( i+ivec2(0,1) ), f-vec2(0.0,1.0) ), 
                     dot( pink_fractal_grad( i+ivec2(1,1) ), f-vec2(1.0,1.0) ), u.x), u.y) * 0.6 + 0.3;
}

// https://iquilezles.org/articles/fbm
float pink_fractal_fbm( in vec2 x )
{    
    float G1 = exp2(-1.0);
    float G2 = exp2(-1.0);
    float f = 1.0;
    float a = 0.5;
    float b = 0.0625;
    float t = 0.0;
    for( int i=0; i<pinkFractalNumOctaves; i++ )
    {
        t += a*pink_fractal_noise(f*x + (0.4 * time() + 0.3 * sin(time() * 0.1 * float(pinkFractalNumOctaves))) * (float(pinkFractalNumOctaves - i) / float(pinkFractalNumOctaves)));
        t += b*pink_fractal_noise(1.5*f*x);
        f *= 2.5;
        a *= G1;
        b *= G2;
    }
    return t;
}

// https://iquilezles.org/articles/warp
float pink_fractal_pattern( in vec2 p )
{
	return pink_fractal_fbm(p + pink_fractal_fbm(p + pink_fractal_fbm(p)));
}
// </END MIT LICENSE>// <BEGIN MIT LICENSE>
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.
// </END MIT LICENSE>

vec3 santas_spirit_hsv2rgb(vec3 c) {
    vec4 K = vec4(1.0, 2.0/3.0, 1.0/3.0, 3.0);
    vec3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
    return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
} // <BEGIN MIT LICENSE>
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.
// </END MIT LICENSE>

vec3 spooky_halloween_hsv2rgb(vec3 c) {
    vec4 K = vec4(1.0, 2.0/3.0, 1.0/3.0, 3.0);
    vec3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
    return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
} // <BEGIN MIT LICENSE>
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.
const int spookyMirageNumOctaves = 2;

// https://www.shadertoy.com/view/XdXGW8
vec2 spooky_mirage_grad( ivec2 z )
{
    int n = z.x+z.y*11111;

    n = (n<<13)^n;
    n = (n*(n*n*15731+789221)+1376312589)>>16;

    n &= 7;
    vec2 gr = vec2(n&1,n>>1)*2.0-1.0;
    return ( n>=6 ) ? vec2(0.0,gr.x) : 
           ( n>=4 ) ? vec2(gr.x,0.0) :
                              gr;                   
}

float spooky_mirage_noise( in vec2 p )
{
    ivec2 i = ivec2(floor( p ));
     vec2 f =       fract( p );
	
	vec2 u = f*f*(3.0-2.0*f);

    return mix( mix( dot( spooky_mirage_grad( i+ivec2(0,0) ), f-vec2(0.0,0.0) ), 
                     dot( spooky_mirage_grad( i+ivec2(1,0) ), f-vec2(1.0,0.0) ), u.x),
                mix( dot( spooky_mirage_grad( i+ivec2(0,1) ), f-vec2(0.0,1.0) ), 
                     dot( spooky_mirage_grad( i+ivec2(1,1) ), f-vec2(1.0,1.0) ), u.x), u.y) * 0.6 + 0.3;
}

// https://iquilezles.org/articles/fbm
float spooky_mirage_fbm( in vec2 x )
{    
    float G1 = exp2(-1.0);
    float f = 1.0;
    float a = 1.0;
    float t = 0.0;
    for( int i=0; i<spookyMirageNumOctaves; i++ )
    {
        t += a*spooky_mirage_noise(f*x + float(i) + sin(time()));
        f *= 2.0;
        a *= G1;
    }
    return t;
}

float spooky_mirage_pattern( in vec2 p )
{
	return spooky_mirage_fbm( p + spooky_mirage_fbm( p + spooky_mirage_fbm( p ) ) );
}
// </END MIT LICENSE>// <BEGIN MIT LICENSE>
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.
// </END MIT LICENSE>

vec3 thanksgiving_feast_hsv2rgb(vec3 c) {
    vec4 K = vec4(1.0, 2.0/3.0, 1.0/3.0, 3.0);
    vec3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
    return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
} 

// <BEGIN MIT LICENSE>
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.

const int voorhees_vengeanceNumOctaves = 5;

vec4 voorhees_vengeance_colormap(float x) {
    x = smoothstep(0.1, 0.7, x) * 0.85 + 0.15;
    
    vec3 color;
    if (x < 0.25) {
        color = mix(vec3(0.08, 0.02, 0.02), vec3(0.286, 0.0, 0.0), x * 4.0);
    } else if (x < 0.5) {
        color = mix(vec3(0.286, 0.0, 0.0), vec3(0.502, 0.0, 0.0), (x - 0.25) * 4.0);
    } else if (x < 0.75) {
        color = mix(vec3(0.502, 0.0, 0.0), vec3(0.8, 0.2, 0.2), (x - 0.5) * 4.0);
    } else {
        color = mix(vec3(0.8, 0.2, 0.2), vec3(0.9, 0.25, 0.2), (x - 0.75) * 4.0);
    }
    
    return vec4(color, 1.0);
}

vec2 voorhees_vengeance_grad(ivec2 z)
{
    int n = z.x+z.y*11111;
    n = (n<<13)^n;
    n = (n*(n*n*15731+789221)+1376312589)>>16;
    n &= 7;
    vec2 gr = vec2(n&1,n>>1)*2.0-1.0;
    return ( n>=6 ) ? vec2(0.0,gr.x) : 
           ( n>=4 ) ? vec2(gr.x,0.0) :
                              gr;                   
}

float voorhees_vengeance_noise(in vec2 p)
{
    ivec2 i = ivec2(floor(p));
    vec2 f = fract(p);
    
    vec2 u = f*f*(3.0-2.0*f);

    return mix(mix(dot(voorhees_vengeance_grad(i+ivec2(0,0)), f-vec2(0.0,0.0)), 
                   dot(voorhees_vengeance_grad(i+ivec2(1,0)), f-vec2(1.0,0.0)), u.x),
              mix(dot(voorhees_vengeance_grad(i+ivec2(0,1)), f-vec2(0.0,1.0)), 
                   dot(voorhees_vengeance_grad(i+ivec2(1,1)), f-vec2(1.0,1.0)), u.x), u.y) * 0.6 + 0.3;
}

float voorhees_vengeance_fbm(in vec2 x)
{    
    float G1 = exp2(-1.2);
    float G2 = exp2(-0.8);
    float f = 1.0;
    float a = 0.6;
    float b = 0.08;
    float t = 0.0;
    
    float time = time() * 1.0;
    vec2 flow = vec2(
        sin(time * 0.6) * 0.4 + cos(time * 1.1) * 0.2, 
        -time + sin(time * 0.3) * 0.25
    );
    
    for(int i=0; i<voorhees_vengeanceNumOctaves; i++)
    {
        float layerTime = time + float(i) * 0.5;
        vec2 offset = flow * float(voorhees_vengeanceNumOctaves - i) / float(voorhees_vengeanceNumOctaves);
        
        offset.x += sin(layerTime * 0.5 + float(i) * 2.0) * 0.3;
        offset.x += cos(layerTime * 0.8 + float(i) * 0.8) * 0.15;
        
        offset.y += cos(layerTime * 0.6 + float(i) * 1.5) * 0.1;
        
        float angle = layerTime * 0.2 + float(i) * 0.3;
        vec2 rotOffset = vec2(cos(angle), sin(angle)) * 0.05;
        
        t += a*voorhees_vengeance_noise(f*x + offset + rotOffset);
        t += b*voorhees_vengeance_noise(2.2*f*x + offset * 0.7 + rotOffset * 0.5);
        f *= 2.8;
        a *= G1;
        b *= G2;
    }
    return t;
}

float voorhees_vengeance_pattern(in vec2 p)
{
    float distortion = voorhees_vengeance_fbm(p * 0.5) * 2.0;
    return voorhees_vengeance_fbm(p + distortion);
}
// </END MIT LICENSE> 


        void main() {
            vec4 texColor = texture(Sampler0, texCoord0);
            vec4 color = vertexColor * ColorModulator;

            if (color.a < 0.01 || texColor.a < 0.01) {
                discard;
            }
            
            if (texColor.b == 0. && texColor.g == 0. && texColor.a > 0. && texColor.a < 1. && texColor.r > 0. && texColor.r < (2. / 255.)) {
                discard;
            }
            
            float a = texColor.a;
            float r = color.r;
            float g = color.g;
            float b = color.b;

            if (texColor.g == 0. && texColor.r == 0. && texColor.b > 0. && texColor.b < (2. / 255.) && texColor.a > 0.) {
                                        if (a < 0.4215686274509804) {
                                                        int stops = 3;
                            vec3 colors[3] = vec3[](
                                vec3(0.7019607843137254, 0.0, 0.0),
vec3(1.0, 0.10196078431372549, 0.10196078431372549),
vec3(1.0, 0.30196078431372547, 0.30196078431372547)
                            );
                            float currentAngle = 0.0;
                            vec2 uv = vec2(gl_FragCoord);
                            float angle = currentAngle + atan(uv.y, uv.x);
    
                            float len = length(uv);
                            uv = vec2(cos(angle) * len, sin(angle) * len);
    
                            float n_pos = uv.x / 400.0;
                            float n_time = time() * -0.5;
    
                            float n = fract(n_pos + n_time) * float(stops);
    
                            int firstColorIndex = int(floor(n));
                            
                            vec3 color1 = toLinear(colors[firstColorIndex]);
                            vec3 color2 = toLinear(colors[(firstColorIndex + 1) % stops]);
                            
                            vec4 gradColor = vec4(markMix(color1, color2, smoothstep(0.0, 1.0, fract(n))), color.a);
                            
                            color = vertexColor * ColorModulator * gradColor;
                        } else                         if (a < 0.42549019607843136) {
                                                        int stops = 2;
                            vec3 colors[2] = vec3[](
                                vec3(0.011764705882352941, 0.9882352941176471, 0.6941176470588235),
vec3(0.7843137254901961, 0.18823529411764706, 1.0)
                            );
                            float currentAngle = 0.0;
                            vec2 uv = vec2(gl_FragCoord);
                            float angle = currentAngle + atan(uv.y, uv.x);
    
                            float len = length(uv);
                            uv = vec2(cos(angle) * len, sin(angle) * len);
    
                            float n_pos = uv.x / 400.0;
                            float n_time = time() * -0.5;
    
                            float n = fract(n_pos + n_time) * float(stops);
    
                            int firstColorIndex = int(floor(n));
                            
                            vec3 color1 = toLinear(colors[firstColorIndex]);
                            vec3 color2 = toLinear(colors[(firstColorIndex + 1) % stops]);
                            
                            vec4 gradColor = vec4(markMix(color1, color2, smoothstep(0.0, 1.0, fract(n))), color.a);
                            
                            color = vertexColor * ColorModulator * gradColor;
                        } else                         if (a < 0.4372549019607843) {
                            // <BEGIN MIT LICENSE>
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.
vec2 uv = gl_FragCoord.xy / ScreenSize.x;

float height = acid_noise(uv * 10.0 + 0.1 * time());
height += acid_noise(uv * 1.0 - 0.1 * time() + vec2(0.5, 0.5));
float col = fract(height * acidColorScale);

float f = fract(height * acidLineScale);
float df = fwidth(height * acidLineScale);

float mask = 1.0 - smoothstep(df * 1.0, df * 2.0, f);

vec3 colorPal = acid_palette(
    col,
    vec3(0.5, 0.5, 0.5),
    vec3(1.0, 1.0, 1.0),
    vec3(1.0, 1.0, 1.0),
    vec3(0.00, 0.33, 0.67)	
);

color = vertexColor * ColorModulator * vec4(colorPal * mask, 1.0);
// </END MIT LICENSE>
                        } else                         if (a < 0.4411764705882353) {
                            // <BEGIN MIT LICENSE>
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.
vec2 uv = gl_FragCoord.xy / ScreenSize.x * 10.0;

color = vertexColor * ColorModulator * haunted_waves_colormap(haunted_waves_pattern(uv));
// </END MIT LICENSE>
                        } else                         if (a < 0.44901960784313727) {
                            // <BEGIN MIT LICENSE>
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.

vec2 uv = gl_FragCoord.xy / ScreenSize.x * 10.0;
vec2 dir = vec2(-0.70710678, 0.70710678);
float slowTime = time() * 0.25;
float w = sin((dot(uv, dir) + slowTime) * 6.75) * 0.5 + 0.5;

vec3 col;
if (w < 0.4) {
    col = mix(vec3(1.0, 0.494, 0.498), vec3(0.494, 1.0, 0.498), w / 0.4);
} else if (w < 0.9) {
    col = mix(vec3(0.494, 1.0, 0.498), vec3(0.494, 0.494, 0.996), (w - 0.4) / 0.5);
} else {
    col = mix(vec3(0.494, 0.494, 0.996), vec3(1.0, 0.494, 0.498), (w - 0.9) / 0.1);
}

color = vertexColor * ColorModulator * vec4(col, 1.0);

// </END MIT LICENSE> 
                        } else                         if (a < 0.48823529411764705) {
                                                        int stops = 5;
                            vec3 colors[5] = vec3[](
                                vec3(1.0, 0.27058823529411763, 0.0),
vec3(1.0, 0.5490196078431373, 0.0),
vec3(1.0, 0.6470588235294118, 0.0),
vec3(0.19607843137254902, 0.803921568627451, 0.19607843137254902),
vec3(0.48627450980392156, 0.9882352941176471, 0.0)
                            );
                            float currentAngle = 0.7853981633974483;
                            vec2 uv = vec2(gl_FragCoord);
                            float angle = currentAngle + atan(uv.y, uv.x);
    
                            float len = length(uv);
                            uv = vec2(cos(angle) * len, sin(angle) * len);
    
                            float n_pos = uv.x / 400.0;
                            float n_time = time() * -0.5;
    
                            float n = fract(n_pos + n_time) * float(stops);
    
                            int firstColorIndex = int(floor(n));
                            
                            vec3 color1 = toLinear(colors[firstColorIndex]);
                            vec3 color2 = toLinear(colors[(firstColorIndex + 1) % stops]);
                            
                            vec4 gradColor = vec4(markMix(color1, color2, smoothstep(0.0, 1.0, fract(n))), color.a);
                            
                            color = vertexColor * ColorModulator * gradColor;
                        } else                         if (a < 0.5) {
                            // <BEGIN MIT LICENSE>
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.
// </END MIT LICENSE>

vec2 q = gl_FragCoord.xy / ScreenSize.xy;
vec2 p = q - 0.5;
p.x *= ScreenSize.x / ScreenSize.y;

vec3 ro = vec3(0, 0, -6.7);
vec3 rd = normalize(vec3(p, 1.3));

vec2 mo = vec2(-0.1, 0.1);
mo.x *= ScreenSize.x / ScreenSize.y;
rd.yz *= borealis_mm2(mo.y);
rd.xz *= borealis_mm2(mo.x + sin(time() * 1.0) * 0.2);

vec2 uv = gl_FragCoord.xy / ScreenSize.x * 5.0;
vec2 dir = vec2(-0.70710678, 0.70710678);
float slowTime = time() * 0.1;
float w = sin((dot(uv, dir) + slowTime) * 6.75) * 0.5 + 0.5;

vec3 bgCol;
if (w < 0.25) {
    bgCol = mix(vec3(0.416, 0.067, 0.796), vec3(0.145, 0.459, 0.988), w / 0.25); 
} else if (w < 0.5) {
    bgCol = mix(vec3(0.145, 0.459, 0.988), vec3(0.416, 0.067, 0.796), (w - 0.25) / 0.25); 
} else if (w < 0.75) {
    bgCol = mix(vec3(0.416, 0.067, 0.796), vec3(0.145, 0.459, 0.988), (w - 0.5) / 0.25); 
} else {
    bgCol = mix(vec3(0.145, 0.459, 0.988), vec3(0.416, 0.067, 0.796), (w - 0.75) / 0.25); 
}

vec3 col = vec3(0.0);
vec3 brd = rd;
float fade = smoothstep(0.0, 0.01, abs(brd.y)) * 0.1 + 0.9;

col = bgCol * fade;

if (rd.y > 0.0) {
    vec4 aur = smoothstep(vec4(0.0), vec4(1.5), borealis_aurora(ro, rd)) * fade;
    col = col * (1.0 - aur.a) + aur.rgb;
} else {
    rd.y = abs(rd.y);
    col = bgCol * fade * 0.6;
    vec4 aur = smoothstep(vec4(0.0), vec4(2.5), borealis_aurora(ro, rd));
    col = col * (1.0 - aur.a) + aur.rgb;
    vec3 pos = ro + ((0.5 - ro.y) / rd.y) * rd;
    float nz2 = borealis_triNoise2d(pos.xz * vec2(0.5, 0.7), 0.4);
    float waterTime = time() * 1.2;
    float waterWave1 = sin(waterTime + pos.x * 2.0) * 0.2 + 0.8;
    float waterWave2 = sin(waterTime * 1.4 + pos.z * 2.0) * 0.2 + 0.8;
    vec3 reflectionColor1 = vec3(0.416, 0.067, 0.796) * 0.3 * waterWave1;
    vec3 reflectionColor2 = vec3(0.145, 0.459, 0.988) * 0.5 * waterWave2;
    col += mix(reflectionColor1, reflectionColor2, nz2 * 0.4);
}

float star = fract(sin(dot(uv * 12.5, vec2(12.9898, 78.233))) * 43758.5453);
star = smoothstep(0.95, 1.0, star) * 0.3;
vec3 stars = vec3(1.0, 1.0, 1.0) * star;
col += stars;

color = vertexColor * ColorModulator * vec4(col, 1.0); 
                        } else                         if (a < 0.503921568627451) {
                            // <BEGIN MIT LICENSE>
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.
vec2 uv = gl_FragCoord.xy / ScreenSize.x * 10.0;

color = vertexColor * ColorModulator * lovestruck_waves_colormap(lovestruck_waves_pattern(uv), uv);
// </END MIT LICENSE>
                        } else                         if (a < 0.5078431372549019) {
                            // <BEGIN MIT LICENSE>
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.
vec2 uv = gl_FragCoord.xy / ScreenSize.x * 10.0;

color = vertexColor * ColorModulator * voorhees_vengeance_colormap(voorhees_vengeance_pattern(uv));
// </END MIT LICENSE> 

                        } else                         if (a < 0.5156862745098039) {
                            // <BEGIN MIT LICENSE>
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.

vec2 uv = gl_FragCoord.xy / ScreenSize.x * 2.0; 
float fastTime = time() * 5.0; 

float angle = 0.0; 
float angleRad = radians(angle);
vec2 dir = vec2(cos(angleRad), sin(angleRad));

float w = fract(dot(uv, dir) * 0.4 + fastTime * 0.1);


vec3 col;
if (w < 0.0125) {  
    col = mix(vec3(0.655, 0.055, 0.753), vec3(0.6, 0.353, 0.918), w / 0.0125); 
} else if (w < 0.025) {  
    col = mix(vec3(0.6, 0.353, 0.918), vec3(0.341, 0.710, 0.910), (w - 0.0125) / 0.0125); 
} else {    
    col = mix(vec3(0.341, 0.710, 0.910), vec3(0.655, 0.055, 0.753), (w - 0.025) / 0.975); 
}
color = vertexColor * ColorModulator * vec4(col, 1.0);

// </END MIT LICENSE> 
                        } else                         if (a < 0.5196078431372549) {
                                                        int stops = 3;
                            vec3 colors[3] = vec3[](
                                vec3(0.8980392156862745, 0.2235294117647059, 0.20784313725490197),
vec3(0.8980392156862745, 0.45098039215686275, 0.45098039215686275),
vec3(0.8980392156862745, 0.2235294117647059, 0.20784313725490197)
                            );
                            float currentAngle = 0.7853981633974483;
                            vec2 uv = vec2(gl_FragCoord);
                            float angle = currentAngle + atan(uv.y, uv.x);
    
                            float len = length(uv);
                            uv = vec2(cos(angle) * len, sin(angle) * len);
    
                            float n_pos = uv.x / 400.0;
                            float n_time = time() * -0.5;
    
                            float n = fract(n_pos + n_time) * float(stops);
    
                            int firstColorIndex = int(floor(n));
                            
                            vec3 color1 = toLinear(colors[firstColorIndex]);
                            vec3 color2 = toLinear(colors[(firstColorIndex + 1) % stops]);
                            
                            vec4 gradColor = vec4(markMix(color1, color2, smoothstep(0.0, 1.0, fract(n))), color.a);
                            
                            color = vertexColor * ColorModulator * gradColor;
                        } else                         if (a < 0.5274509803921569) {
                            // <BEGIN MIT LICENSE>
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.

vec2 uv = gl_FragCoord.xy / ScreenSize.x * 10.0;
vec2 dir = vec2(-0.70710678, 0.70710678);
float slowTime = time() * 0.25;
float w = sin((dot(uv, dir) + slowTime) * 10.0) * 0.5 + 0.5;
vec3 col;
if (w < 0.5) {
    col = mix(vec3(1.0, 0.0902, 0.1373), vec3(1.0, 1.0, 1.0), w * 2.0);
} else {
    col = mix(vec3(1.0, 1.0, 1.0), vec3(1.0, 0.0902, 0.1373), (w - 0.5) * 2.0);
}

color = vertexColor * ColorModulator * vec4(col, 1.0);

// </END MIT LICENSE>
                        } else if (a < 0.5352941176470588) {
    
} else                         if (a < 0.5470588235294117) {
                            // <BEGIN MIT LICENSE>
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.
// </END MIT LICENSE>

vec2 uv = gl_FragCoord.xy / ScreenSize.x * 10.0;

vec3 col = festive_flicker_pattern(uv);
color = vertexColor * ColorModulator * vec4(col, 1.0);

                        } else                         if (a < 0.5627450980392157) {
                                                        int stops = 5;
                            vec3 colors[5] = vec3[](
                                vec3(0.9411764705882353, 0.9019607843137255, 0.5490196078431373),
vec3(0.8235294117647058, 0.7058823529411765, 0.5490196078431373),
vec3(1.0, 0.7137254901960784, 0.7568627450980392),
vec3(0.8666666666666667, 0.6274509803921569, 0.8666666666666667),
vec3(0.6901960784313725, 0.8784313725490196, 0.9019607843137255)
                            );
                            float currentAngle = 0.7853981633974483;
                            vec2 uv = vec2(gl_FragCoord);
                            float angle = currentAngle + atan(uv.y, uv.x);
    
                            float len = length(uv);
                            uv = vec2(cos(angle) * len, sin(angle) * len);
    
                            float n_pos = uv.x / 400.0;
                            float n_time = time() * -0.5;
    
                            float n = fract(n_pos + n_time) * float(stops);
    
                            int firstColorIndex = int(floor(n));
                            
                            vec3 color1 = toLinear(colors[firstColorIndex]);
                            vec3 color2 = toLinear(colors[(firstColorIndex + 1) % stops]);
                            
                            vec4 gradColor = vec4(markMix(color1, color2, smoothstep(0.0, 1.0, fract(n))), color.a);
                            
                            color = vertexColor * ColorModulator * gradColor;
                        } else                         if (a < 0.5666666666666667) {
                                                        int stops = 3;
                            vec3 colors[3] = vec3[](
                                vec3(0.9372549019607843, 0.3254901960784314, 0.3137254901960784),
vec3(1.0, 1.0, 1.0),
vec3(0.4, 0.7333333333333333, 0.41568627450980394)
                            );
                            float currentAngle = 0.0;
                            vec2 uv = vec2(gl_FragCoord);
                            float angle = currentAngle + atan(uv.y, uv.x);
    
                            float len = length(uv);
                            uv = vec2(cos(angle) * len, sin(angle) * len);
    
                            float n_pos = uv.x / 400.0;
                            float n_time = time() * -0.5;
    
                            float n = fract(n_pos + n_time) * float(stops);
    
                            int firstColorIndex = int(floor(n));
                            
                            vec3 color1 = toLinear(colors[firstColorIndex]);
                            vec3 color2 = toLinear(colors[(firstColorIndex + 1) % stops]);
                            
                            vec4 gradColor = vec4(markMix(color1, color2, smoothstep(0.0, 1.0, fract(n))), color.a);
                            
                            color = vertexColor * ColorModulator * gradColor;
                        } else                         if (a < 0.5705882352941176) {
                            // <BEGIN MIT LICENSE>
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.
vec2 uv = gl_FragCoord.xy / ScreenSize.x * 10.0;

color = vertexColor * ColorModulator * flickering_flame_colormap(flickering_flame_pattern(uv));
// </END MIT LICENSE> 
                        } else                         if (a < 0.5745098039215686) {
                            // <BEGIN MIT LICENSE>
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.

vec2 uv = gl_FragCoord.xy / ScreenSize.x * 10.0;
vec2 dir = vec2(-0.70710678, 0.70710678);
float slowTime = time() * 0.25;
float w = sin((dot(uv, dir) + slowTime) * 6.75) * 0.5 + 0.5;

vec3 col;
if (w < 0.333) {
    col = mix(vec3(0.722, 0.243, 0.180), vec3(0.769, 0.533, 0.290), w / 0.333); 
} else if (w < 0.666) {
    col = mix(vec3(0.769, 0.533, 0.290), vec3(0.827, 0.549, 0.169), (w - 0.333) / 0.333); 
} else {
    col = mix(vec3(0.827, 0.549, 0.169), vec3(0.722, 0.243, 0.180), (w - 0.666) / 0.334); 
}

color = vertexColor * ColorModulator * vec4(col, 1.0);

// </END MIT LICENSE> 


                        } else                         if (a < 0.5862745098039216) {
                                                        int stops = 4;
                            vec3 colors[4] = vec3[](
                                vec3(0.11764705882352941, 0.5882352941176471, 0.0),
vec3(1.0, 0.9490196078431372, 0.0),
vec3(1.0, 0.0, 0.0),
vec3(1.0, 0.9490196078431372, 0.0)
                            );
                            float currentAngle = 0.0;
                            vec2 uv = vec2(gl_FragCoord);
                            float angle = currentAngle + atan(uv.y, uv.x);
    
                            float len = length(uv);
                            uv = vec2(cos(angle) * len, sin(angle) * len);
    
                            float n_pos = uv.x / 400.0;
                            float n_time = time() * -0.5;
    
                            float n = fract(n_pos + n_time) * float(stops);
    
                            int firstColorIndex = int(floor(n));
                            
                            vec3 color1 = toLinear(colors[firstColorIndex]);
                            vec3 color2 = toLinear(colors[(firstColorIndex + 1) % stops]);
                            
                            vec4 gradColor = vec4(markMix(color1, color2, smoothstep(0.0, 1.0, fract(n))), color.a);
                            
                            color = vertexColor * ColorModulator * gradColor;
                        } else                         if (a < 0.5941176470588235) {
                            // <BEGIN MIT LICENSE>
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.
// </END MIT LICENSE>

vec2 uv = gl_FragCoord.xy / ScreenSize.x * 10.0; // Scale for text size

vec3 col = noxs_veil_pattern(uv);
color = vertexColor * ColorModulator * vec4(col, 1.0); 
                        } else                         if (a < 0.6019607843137255) {
                            // <BEGIN MIT LICENSE>
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.
vec2 uv = gl_FragCoord.xy / ScreenSize.x * 10.0;

color = vertexColor * ColorModulator * case_top_colormap(case_top_pattern(uv));
// </END MIT LICENSE> 
                        } else                         if (a < 0.6058823529411764) {
                                                        int stops = 3;
                            vec3 colors[3] = vec3[](
                                vec3(0.0, 1.0, 1.0),
vec3(0.0, 0.7490196078431373, 1.0),
vec3(0.9803921568627451, 0.9803921568627451, 0.9803921568627451)
                            );
                            float currentAngle = 0.0;
                            vec2 uv = vec2(gl_FragCoord);
                            float angle = currentAngle + atan(uv.y, uv.x);
    
                            float len = length(uv);
                            uv = vec2(cos(angle) * len, sin(angle) * len);
    
                            float n_pos = uv.x / 400.0;
                            float n_time = time() * -0.5;
    
                            float n = fract(n_pos + n_time) * float(stops);
    
                            int firstColorIndex = int(floor(n));
                            
                            vec3 color1 = toLinear(colors[firstColorIndex]);
                            vec3 color2 = toLinear(colors[(firstColorIndex + 1) % stops]);
                            
                            vec4 gradColor = vec4(markMix(color1, color2, smoothstep(0.0, 1.0, fract(n))), color.a);
                            
                            color = vertexColor * ColorModulator * gradColor;
                        } else if (a < 0.6372549019607843) {
    
} else                         if (a < 0.6411764705882352) {
                            // <BEGIN MIT LICENSE>
// Permission and commercial license was obtained from the original author:
// MIT License
//
// Copyright (c) 2024 George Azmaipharashvili
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.
float mr = min(ScreenSize.x, ScreenSize.y);
vec2 uv = (vec2(gl_FragCoord) * 2.0 - ScreenSize.xy) / mr;

float iTime = time();

float d = -iTime * 0.5;
float a = 0.0;
for (float i = 0.0; i < 8.0; ++i) {
    a += cos(i - d - a * uv.x);
    d += sin(uv.y * i + a);
}
d += iTime * 0.5;
vec3 col = vec3(cos(uv * vec2(d, a)) * 0.6 + 0.4, cos(a + d) * 0.5 + 0.5);
col = cos(col * cos(vec3(d, a, 2.5)) * 0.5 + 0.5);
vec4 gradColor = vec4(col,color.a);

color = vertexColor * ColorModulator * gradColor;
// </END MIT LICENSE>
                        } else                         if (a < 0.6529411764705882) {
                            // <BEGIN MIT LICENSE>
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.

vec2 uv = gl_FragCoord.xy / ScreenSize.x * 10.0;
vec2 dir = vec2(-0.70710678, 0.70710678);
float slowTime = time() * 0.25;
float w = sin((dot(uv, dir) + slowTime) * 6.75) * 0.5 + 0.5;

vec3 col;
if (w < 0.25) {
    col = mix(vec3(0.322, 0.0, 0.416), vec3(0.804, 0.067, 0.231), w / 0.25); 
} else if (w < 0.5) {
    col = mix(vec3(0.804, 0.067, 0.231), vec3(1.0, 0.463, 0.0), (w - 0.25) / 0.25); 
} else if (w < 0.75) {
    col = mix(vec3(1.0, 0.463, 0.0), vec3(1.0, 0.663, 0.0), (w - 0.5) / 0.25); 
} else {
    col = mix(vec3(1.0, 0.663, 0.0), vec3(0.322, 0.0, 0.416), (w - 0.75) / 0.25); 
}

color = vertexColor * ColorModulator * vec4(col, 1.0);

// </END MIT LICENSE> 
                        } else if (a < 0.6568627450980392) {
    
} else                         if (a < 0.6686274509803921) {
                            r = clamp(r + rand(texCoord0) / 2., 0., 1.);
g = clamp(g + rand(texCoord0) / 2., 0., 1.);
b = clamp(b + rand(texCoord0) / 2., 0., 1.);
vec3 result = vec3(r, g, b);
color = vec4(result, color.a);

                        } else                         if (a < 0.6725490196078431) {
                                                        int stops = 4;
                            vec3 colors[4] = vec3[](
                                vec3(0.7843137254901961, 0.0392156862745098, 0.5764705882352941),
vec3(0.7137254901960784, 0.9450980392156862, 0.7372549019607844),
vec3(0.5019607843137255, 0.5098039215686274, 0.5647058823529412),
vec3(0.9372549019607843, 0.37254901960784315, 0.5490196078431373)
                            );
                            float currentAngle = 0.7853981633974483;
                            vec2 uv = vec2(gl_FragCoord);
                            float angle = currentAngle + atan(uv.y, uv.x);
    
                            float len = length(uv);
                            uv = vec2(cos(angle) * len, sin(angle) * len);
    
                            float n_pos = uv.x / 400.0;
                            float n_time = time() * -0.5;
    
                            float n = fract(n_pos + n_time) * float(stops);
    
                            int firstColorIndex = int(floor(n));
                            
                            vec3 color1 = toLinear(colors[firstColorIndex]);
                            vec3 color2 = toLinear(colors[(firstColorIndex + 1) % stops]);
                            
                            vec4 gradColor = vec4(markMix(color1, color2, smoothstep(0.0, 1.0, fract(n))), color.a);
                            
                            color = vertexColor * ColorModulator * gradColor;
                        } else if (a < 0.6764705882352942) {
    
} else                         if (a < 0.6803921568627451) {
                            // <BEGIN MIT LICENSE>
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.
vec2 uv = gl_FragCoord.xy / ScreenSize.x * 30.0;

vec3 outputColor = vec3(0.4, 0.2, 0.2);
outputColor = mix(outputColor, vec3(1.5, 0.4, 0.5), 1.5 * spooky_mirage_pattern(uv + vec2(cos(time() * 0.2), sin(time() * 0.5)) + vec2(1.2, 1.3)));
outputColor = mix(outputColor, vec3(1.5, 1.6, 0.3), 0.7 * spooky_mirage_pattern(uv + vec2(cos(time() * 0.3), sin(time() * 0.3)) + sin(time() * 0.1) + vec2(3.4, 3.7)));
outputColor = mix(outputColor, vec3(0.6, 0.6, 1.0), 0.9 * spooky_mirage_pattern(uv + vec2(cos(time() * 0.3), sin(time() * 0.6)) + sin(time() * 0.4) + vec2(2.0, 6.0)));

color = vertexColor * ColorModulator * vec4(outputColor, 1.0);
// </END MIT LICENSE>
                        } else                         if (a < 0.6882352941176471) {
                            // <BEGIN MIT LICENSE>
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.
vec2 uv = gl_FragCoord.xy / ScreenSize.x * 10.0;

color = vertexColor * ColorModulator * binxs_stripes_colormap(binxs_stripes_pattern(uv));
// </END MIT LICENSE> 

                        } else                         if (a < 0.7274509803921568) {
                            // <BEGIN MIT LICENSE>
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.
vec2 uv = gl_FragCoord.xy / ScreenSize.x * 10.0;

color = vertexColor * ColorModulator * pink_fractal_colormap(pink_fractal_pattern(uv));
// </END MIT LICENSE>
                        } else                         if (a < 0.7392156862745098) {
                            // <BEGIN MIT LICENSE>
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.

vec2 uv = gl_FragCoord.xy / ScreenSize.x * 10.0;
vec2 dir = vec2(-0.70710678, 0.70710678);
float slowTime = time() * 0.25;
float w = sin((dot(uv, dir) + slowTime) * 10.0) * 0.5 + 0.5;
vec3 col;
if (w < 0.5) {
    col = mix(vec3(1.0, 0.0902, 0.2667), vec3(1.0, 1.0, 1.0), w * 2.0);
} else {
    col = mix(vec3(1.0, 1.0, 1.0), vec3(0.1608, 0.4745, 1.0), (w - 0.5) * 2.0);
}

color = vertexColor * ColorModulator * vec4(col, 1.0);

// </END MIT LICENSE>
                        } else if (a < 0.7470588235294118) {
    
} else                         if (a < 0.7588235294117647) {
                                                        int stops = 3;
                            vec3 colors[3] = vec3[](
                                vec3(0.7215686274509804, 0.24313725490196078, 0.1803921568627451),
vec3(0.7686274509803922, 0.5333333333333333, 0.2901960784313726),
vec3(0.8274509803921568, 0.5490196078431373, 0.16862745098039217)
                            );
                            float currentAngle = 0.0;
                            vec2 uv = vec2(gl_FragCoord);
                            float angle = currentAngle + atan(uv.y, uv.x);
    
                            float len = length(uv);
                            uv = vec2(cos(angle) * len, sin(angle) * len);
    
                            float n_pos = uv.x / 400.0;
                            float n_time = time() * -0.5;
    
                            float n = fract(n_pos + n_time) * float(stops);
    
                            int firstColorIndex = int(floor(n));
                            
                            vec3 color1 = toLinear(colors[firstColorIndex]);
                            vec3 color2 = toLinear(colors[(firstColorIndex + 1) % stops]);
                            
                            vec4 gradColor = vec4(markMix(color1, color2, smoothstep(0.0, 1.0, fract(n))), color.a);
                            
                            color = vertexColor * ColorModulator * gradColor;
                        } else                         if (a < 0.7823529411764706) {
                                                        int stops = 4;
                            vec3 colors[4] = vec3[](
                                vec3(1.0, 0.49411764705882355, 0.4980392156862745),
vec3(0.49411764705882355, 1.0, 0.4980392156862745),
vec3(0.49411764705882355, 0.49411764705882355, 0.996078431372549),
vec3(1.0, 0.4980392156862745, 0.49411764705882355)
                            );
                            float currentAngle = 0.7853981633974483;
                            vec2 uv = vec2(gl_FragCoord);
                            float angle = currentAngle + atan(uv.y, uv.x);
    
                            float len = length(uv);
                            uv = vec2(cos(angle) * len, sin(angle) * len);
    
                            float n_pos = uv.x / 400.0;
                            float n_time = time() * -0.5;
    
                            float n = fract(n_pos + n_time) * float(stops);
    
                            int firstColorIndex = int(floor(n));
                            
                            vec3 color1 = toLinear(colors[firstColorIndex]);
                            vec3 color2 = toLinear(colors[(firstColorIndex + 1) % stops]);
                            
                            vec4 gradColor = vec4(markMix(color1, color2, smoothstep(0.0, 1.0, fract(n))), color.a);
                            
                            color = vertexColor * ColorModulator * gradColor;
                        }
            } else {
                color = texColor * color;
            }

            fragColor = apply_fog(color, sphericalVertexDistance, cylindricalVertexDistance, FogEnvironmentalStart, FogEnvironmentalEnd, FogRenderDistanceStart, FogRenderDistanceEnd, FogColor);

            //1080p 2 GUI: 2187
            if (vertexDistance > 2020.0 && isScoreboardNumber(fragColor) && abs(glpos.x / glpos.w - 0.9875) < 0.08) discard;
        }