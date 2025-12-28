        #version 150
        
        #moj_import <minecraft:fog.glsl> 
#moj_import <minecraft:globals.glsl> 
#moj_import <minecraft:dynamictransforms.glsl>
#moj_import <minecraft:projection.glsl> 

        in vec3 Position;
        in vec4 Color;
        in vec2 UV0;
        in ivec2 UV2;

        uniform sampler2D Sampler0;
        uniform sampler2D Sampler2;

        
        out float sphericalVertexDistance;
out float cylindricalVertexDistance;
        out float vertexDistance;
        out vec4 vertexColor;
        out vec2 texCoord0;
        out vec4 glpos;

        float time() {
            return GameTime * 1200.;
        }
        
        vec2 charPos() {
            int index = gl_VertexID % 4;
            float x = Position.x;
            float y = Position.y;

            if (index == 2 || index == 3) {
                x -= 8.;
            }

            if (index == 1 || index == 2) {
                y -= 8.;
            }

            if (fract(Position.z + 0.01) < 0.02) {
                x -= 1.;
                y -= 1.;
            }

            return vec2(x, y);
        }
        
        bool left() {
            int index = gl_VertexID % 4;
            return index == 0 || index == 1;
        }

        bool top() {
            int index = gl_VertexID % 4;
            return index == 0 || index == 3;
        }

        float rand(vec2 p) {
            float t = floor(time() * 20.) / 10.;
            return fract(sin(dot(p, vec2(t * 12.9898, t * 78.233))) * 43758.5453);
        }

        float shakeNoise(vec2 p, float freq ){
	float unit = ScreenSize.x / freq;
	vec2 ij = floor(p / unit);
	vec2 xy = mod(p, unit) / unit;
	xy = .5 * (1. -cos(3.141 * xy));
	float a = rand((ij + vec2(0., 0.)));
	float b = rand((ij + vec2(1., 0.)));
	float c = rand((ij + vec2(0., 1.)));
	float d = rand((ij + vec2(1., 1.)));
	float x1 = mix(a, b, xy.x);
	float x2 = mix(c, d, xy.x);
	return mix(x1, x2, xy.y);
}

float shapePNoise(vec2 p, int res) {
	float persistance = .5;
	float n = 0.;
	float normK = 0.;
	float f = 4.;
	float amp = 1.;
	int iCount = 0;
	for (int i = 0; i<50; i++){
		n += amp * shakeNoise(p, f);
		f *= 2.;
		normK += amp;
		amp *= persistance;
		if (iCount == res) break;
		iCount++;
	}
	float nf = n / normK;
	return nf * nf * nf * nf;
}

        void main() {
            float x = Position.x;
            float y = Position.y;
            float tx = UV0.x;
            float ty = UV0.y;
            bool isLeft = left();
            bool isTop = top();
        
            vec4 texColor = vec4(1., 1., 1., 1.);
            if (isTop && isLeft) {
                texColor = texture(Sampler0, UV0 + vec2(.5 / 255., .5 / 255.));
            } else if (isTop && !isLeft) {
                texColor = texture(Sampler0, UV0 + vec2(-7.5 / 255., .5 / 255.));
            } else if (!isTop && isLeft) {
                texColor = texture(Sampler0, UV0 + vec2(.5 / 255., -7.5 / 255.));
            } else if (!isTop && !isLeft) {
                texColor = texture(Sampler0, UV0 + vec2(-7.5 / 255., -7.5 / 255.));
            }
            float a = texColor.a;
        
            if (a > 0. && texColor.g == 0. && texColor.b < (2. / 255.) && texColor.r < (2. / 255.) && (texColor.b > 0. || texColor.r > 0.)) {
                if (a < 0.4215686274509804) {
    
} else if (a < 0.42549019607843136) {
    
} else if (a < 0.4372549019607843) {
    
} else if (a < 0.4411764705882353) {
    
} else if (a < 0.44901960784313727) {
    
} else if (a < 0.48823529411764705) {
    
} else if (a < 0.5) {
    
} else if (a < 0.503921568627451) {
    
} else if (a < 0.5078431372549019) {
    
} else if (a < 0.5156862745098039) {
    
} else if (a < 0.5196078431372549) {
    
} else if (a < 0.5274509803921569) {
    
} else                         if (a < 0.5352941176470588) {
                            x += (shapePNoise(charPos() * 100., 50)) * 3.;
y += (shapePNoise(charPos() * 100. + 1000., 10)) * 3.;
                        } else if (a < 0.5470588235294117) {
    
} else if (a < 0.5627450980392157) {
    
} else if (a < 0.5666666666666667) {
    
} else if (a < 0.5705882352941176) {
    
} else if (a < 0.5745098039215686) {
    
} else if (a < 0.5862745098039216) {
    
} else if (a < 0.5941176470588235) {
    
} else                         if (a < 0.6019607843137255) {
                            vec2 pos = charPos();
float speed = 3.0;
float period = 10.0;
float duration = 1.5;
float delta = mod((time() * speed - pos.x / 10), period);
if (delta > 0.0 && delta < duration) {
    float offset = delta / duration;
    float warp = sin(offset * 2 * 3.141) * 4.;
    float total = sin(offset * 3.141);
    x -= total * 4.;
    if (left()) {
        x -= total * .5;
        x += abs(warp);
        if (offset > 0.25 && offset < 0.75) {
            tx += (8. / 256.);
        }
    } else {
        x += total * .5;
        x -= abs(warp);
        if (offset > 0.25 && offset < 0.75) {
            tx -= (8. / 256.);
        }
    }
    if (!top()) {
        y += total * .5;
    } else {
        y -= total * .5;
    }
}
                        } else if (a < 0.6058823529411764) {
    
} else                         if (a < 0.6372549019607843) {
                            vec2 pos = charPos();
float speed = 3.0;
float period = 10.0;
float duration = 1.5;
float delta = mod((time() * speed - pos.x / 10), period);
if (delta > 0.0 && delta < duration) {
    float offset = delta / duration;
    float warp = sin(offset * 2 * 3.141) * 4.;
    float total = sin(offset * 3.141);
    x -= total * 4.;
    if (left()) {
        x -= total * .5;
        x += abs(warp);
        if (offset > 0.25 && offset < 0.75) {
            tx += (8. / 256.);
        }
    } else {
        x += total * .5;
        x -= abs(warp);
        if (offset > 0.25 && offset < 0.75) {
            tx -= (8. / 256.);
        }
    }
    if (!top()) {
        y += total * .5;
    } else {
        y -= total * .5;
    }
}
                        } else if (a < 0.6411764705882352) {
    
} else if (a < 0.6529411764705882) {
    
} else                         if (a < 0.6568627450980392) {
                            vec2 pos = charPos();
float speed = 5.0;
float period = 10.0;
float duration = 2.0;
float delta = mod((time() * speed - pos.x / 10), period);
if (delta > 0.0 && delta < duration) {
    float offset = delta / duration;
    y += clamp(sin(offset * 3.141) * 8., 0.0, 0.5);
    if (offset < 0.9) {
        y -= sin(offset * 3.141 * 1.11) * 2.6;
    }
}
                        } else if (a < 0.6686274509803921) {
    
} else if (a < 0.6725490196078431) {
    
} else                         if (a < 0.6764705882352942) {
                            vec2 pos = charPos();
y -= sin(time() * 5. + pos.x * 30. * 2 * 3.141) * 1.;
                        } else if (a < 0.6803921568627451) {
    
} else if (a < 0.6882352941176471) {
    
} else if (a < 0.7274509803921568) {
    
} else if (a < 0.7392156862745098) {
    
} else                         if (a < 0.7470588235294118) {
                            vec2 pos = charPos();
if (top()) {
    x -= cos(time() * 1. * 2 * 3.141) * 2.;
    y += abs(sin(time() * 1. * 2 * 3.141)) * 4.;
}
                        } else if (a < 0.7588235294117647) {
    
} else if (a < 0.7823529411764706) {
    
}
            }
        
            gl_Position = ProjMat * ModelViewMat * vec4(x, y, Position.z, 1.0);

            sphericalVertexDistance = fog_spherical_distance(Position);
cylindricalVertexDistance = fog_cylindrical_distance(Position);
            vertexDistance = length((ModelViewMat * vec4(Position, 1.0)).xyz);
            vertexColor = Color * texelFetch(Sampler2, UV2 / 16, 0);
            
            texCoord0 = vec2(tx, ty);
            glpos = gl_Position;
        }