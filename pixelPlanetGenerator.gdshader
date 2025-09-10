shader_type canvas_item;

uniform float radius2 = 1.0;
uniform float radius = 0.95;
uniform float pixel_size = 0.01;
uniform int cell_amount = 6;
uniform vec3 period = vec3(10., 10., 10.);

//to 1d functions
float rand3dTo1d(vec3 value, vec3 dotDir){
    vec3 smallValue = sin(value);
    float random = dot(smallValue, dotDir);
    random = fract(sin(random) * 143758.5453);
    return random;
}

float rand2dTo1d(vec2 value, vec2 dotDir){
    vec2 smallValue = sin(value);
    float random = dot(smallValue, dotDir);
    random = fract(sin(random) * 143758.5453);
    return random;
}

float rand1dTo1d(float value, float mutator){
	float random = fract(sin(value + mutator) * 143758.5453);
	return random;
}

//to 2d functions
vec2 rand3dTo2d(vec3 value){
    return vec2(
        rand3dTo1d(value, vec3(12.989, 78.233, 37.719)),
        rand3dTo1d(value, vec3(39.346, 11.135, 83.155))
    );
}

vec2 rand2dTo2d(vec2 value){
    return vec2(
        rand2dTo1d(value, vec2(12.989, 78.233)),
        rand2dTo1d(value, vec2(39.346, 11.135))
    );
}

vec2 rand1dTo2d(float value){
    return vec2(
        rand1dTo1d(value, 3.9812),
        rand1dTo1d(value, 7.1536)
    );
}

//to 3d functions
vec3 rand3dTo3d(vec3 value){
    return vec3(
        rand3dTo1d(value, vec3(12.989, 78.233, 37.719)),
        rand3dTo1d(value, vec3(39.346, 11.135, 83.155)),
        rand3dTo1d(value, vec3(73.156, 52.235, 09.151))
    );
}

vec3 rand2dTo3d(vec2 value){
    return vec3(
        rand2dTo1d(value, vec2(12.989, 78.233)),
        rand2dTo1d(value, vec2(39.346, 11.135)),
        rand2dTo1d(value, vec2(73.156, 52.235))
    );
}

vec3 rand1dTo3d(float value){
    return vec3(
        rand1dTo1d(value, 3.9812),
        rand1dTo1d(value, 7.1536),
        rand1dTo1d(value, 5.7241)
    );
}

/*
void whiteNoisefragment() {
	float pixel_size = 1.0;
	vec2 uv = UV * 2.0 - 1.0;
	//vec2 pixelated_uv = floor(uv / pixel_size) * pixel_size + (pixel_size * 0.5);
	
	float dis = distance(vec2(0.0, 0.0), uv);

    // Compute Z using the sphere equation
    float z = sqrt(radius * radius - uv.x * uv.x - uv.y * uv.y);
	
	vec3 position = vec3(uv, z);
	vec3 positionCell = floor(position / pixel_size);
	
	float valueR = rand3dTo1d(positionCell, vec3(12.989, 78.233, 37.719));
	float valueG = rand3dTo1d(positionCell, vec3(39.346, 11.135, 83.155));
	float valueB = rand3dTo1d(positionCell, vec3(73.156, 52.235, 09.151));
	COLOR = vec4(valueR, valueG, valueB, 1.0f);
}
*/

float easeIn(float interpolator){
	return interpolator * interpolator;
}

float easeOut(float interpolator){
    return 1.0 - easeIn(1.0 - interpolator);
}

float easeInOut(float interpolator){
    float easeInValue = easeIn(interpolator);
    float easeOutValue = easeOut(interpolator);
    return mix(easeInValue, easeOutValue, interpolator);
}

float ValueNoise2d(vec2 value){
    float upperLeftCell = rand2dTo1d(vec2(floor(value.x), ceil(value.y)), vec2(12.9898, 78.233));
    float upperRightCell = rand2dTo1d(vec2(ceil(value.x), ceil(value.y)), vec2(12.9898, 78.233));
    float lowerLeftCell = rand2dTo1d(vec2(floor(value.x), floor(value.y)), vec2(12.9898, 78.233));
    float lowerRightCell = rand2dTo1d(vec2(ceil(value.x), floor(value.y)), vec2(12.9898, 78.233));

    float interpolatorX = easeInOut(fract(value.x));
    float interpolatorY = easeInOut(fract(value.y));

    float upperCells = mix(upperLeftCell, upperRightCell, interpolatorX);
    float lowerCells = mix(lowerLeftCell, lowerRightCell, interpolatorX);

    float noise = mix(lowerCells, upperCells, interpolatorY);
    return noise;
}

vec3 ValueNoise3d(vec3 value){
	//TODO unroll loops
    float interpolatorX = easeInOut(fract(value.x));
    float interpolatorY = easeInOut(fract(value.y));
    float interpolatorZ = easeInOut(fract(value.z));

    vec3 cellNoiseZ[2];
    for(int z=0;z<=1;z++){
        vec3 cellNoiseY[2];
        for(int y=0;y<=1;y++){
            vec3 cellNoiseX[2];
            for(int x=0;x<=1;x++){
                vec3 cell = floor(value) + vec3(float(x), float(y), float(z));
                cellNoiseX[x] = rand3dTo3d(cell);
            }
            cellNoiseY[y] = mix(cellNoiseX[0], cellNoiseX[1], interpolatorX);
        }
        cellNoiseZ[z] = mix(cellNoiseY[0], cellNoiseY[1], interpolatorY);
    }
    vec3 noise = mix(cellNoiseZ[0], cellNoiseZ[1], interpolatorZ);
    return noise;
}

float perlinNoise1d(float value){
	float fraction = fract(value);
	
	float interpolator = easeInOut(fraction);

    float previousCellInclination = rand1dTo1d(floor(value), 0.546) * 2.0 - 1.0;
	float nextCellInclination = rand1dTo1d(ceil(value), 0.546) * 2.0 - 1.0;
    float previousCellLinePoint = previousCellInclination * fraction;
    float nextCellLinePoint = nextCellInclination * (fraction - 1.0);
    
    return mix(previousCellLinePoint, nextCellLinePoint, interpolator);
}

float perlinNoise2d(vec2 value){
	
	vec2 lowerLeftDirection = rand2dTo2d(vec2(floor(value.x), floor(value.y))) * 2.0 - 1.0;
	vec2 lowerRightDirection = rand2dTo2d(vec2(ceil(value.x), floor(value.y))) * 2.0 - 1.0;
	vec2 upperLeftDirection = rand2dTo2d(vec2(floor(value.x), ceil(value.y))) * 2.0 - 1.0;
	vec2 upperRightDirection = rand2dTo2d(vec2(ceil(value.x), ceil(value.y))) * 2.0 - 1.0;
	
	vec2 fraction = fract(value);
	
	float lowerLeftFunctionValue = dot(lowerLeftDirection, (fraction - vec2(0.0, 0.0)));
	float lowerRightFunctionValue = dot(lowerRightDirection, (fraction - vec2(1.0, 0.0)));
	float upperLeftFunctionValue = dot(upperLeftDirection, (fraction - vec2(0.0, 1.0)));
	float upperRightFunctionValue = dot(upperRightDirection, (fraction - vec2(1.0, 1.0)));
	
	float interpolatorX = easeInOut(fraction.x);
	float interpolatorY = easeInOut(fraction.y);
	
	float lowerCells = mix(lowerLeftFunctionValue, lowerRightFunctionValue, interpolatorX);
	float upperCells = mix(upperLeftFunctionValue, upperRightFunctionValue, interpolatorX);
	
	float noise = mix(lowerCells, upperCells, interpolatorY);
	
	return noise;
}

float perlinNoise3d(vec3 value){
    vec3 fraction = fract(value);

    float interpolatorX = easeInOut(fraction.x);
    float interpolatorY = easeInOut(fraction.y);
    float interpolatorZ = easeInOut(fraction.z);

    float cellNoiseZ[2];
    for(int z=0;z<=1;z++){
        float cellNoiseY[2];
        for(int y=0;y<=1;y++){
            float cellNoiseX[2];
            for(int x=0;x<=1;x++){
                vec3 cell = floor(value) + vec3(float(x), float(y), float(z));
                vec3 cellDirection = rand3dTo3d(cell) * 2.0 - 1.0;
                vec3 compareVector = fraction - vec3(float(x), float(y), float(z));
                cellNoiseX[x] = dot(cellDirection, compareVector);
            }
            cellNoiseY[y] = mix(cellNoiseX[0], cellNoiseX[1], interpolatorX);
        }
        cellNoiseZ[z] = mix(cellNoiseY[0], cellNoiseY[1], interpolatorY);
    }
    float noise = mix(cellNoiseZ[0], cellNoiseZ[1], interpolatorZ);
    return noise;
}

float sampleLayeredNoise1d(float value){
    float noise = 0.0;
    float frequency = 1.0;
    float factor = 1.0;
	
	int octaves = 4;
	float persistance = 0.4;
	float roughness = 3.0;
    for(int i=0; i<octaves; i++){
        noise = noise + perlinNoise1d(value * frequency + float(i) * 0.2354) * factor;
        factor *= persistance;
        frequency *= roughness;
    }

    return noise;
}

float sampleLayeredNoise2d(vec2 value){
    float noise = 0.0;
    float frequency = 1.0;
    float factor = 1.0;
	
	int octaves = 4;
	float persistance = 0.4;
	float roughness = 3.0;
    for(int i=0; i<octaves; i++){
        noise = noise + perlinNoise2d(value * frequency + float(i) * 0.72354) * factor;
        factor *= persistance;
        frequency *= roughness;
    }

    return noise;
}

float sampleLayeredNoise3d(vec3 value){
    float noise = 0.0;
    float frequency = 1.0;
    float factor = 1.0;
	
	int octaves = 4;
	float persistance = 0.4;
	float roughness = 3.0;
    for(int i=0; i<octaves; i++){
        noise = noise + perlinNoise3d(value * frequency + float(i) * 0.2354) * factor;
        factor *= persistance;
        frequency *= roughness;
    }

    return noise;
}

vec3 modulo(vec3 divident, vec3 divisor){
	vec3 positiveDivident = mod(divident, divisor) + divisor;
	return mod(positiveDivident, divisor);
}

vec3 random(vec3 value){
	vec3 return_value = vec3( dot(value, vec3(127.1,311.7, 201.9) ),
				  dot(value, vec3(269.5,183.3, 367.7) ),
				  dot(value, vec3(245.1,367.7, 105.6) ) );
	return -1.0 + 2.0 * fract(sin(return_value) * 43758.5453123);
}

float seamless_noise(vec3 position, vec3 _period) {
	position = position * float(cell_amount);
	vec3 cellsMinimum = floor(position);
	vec3 cellsMaximum = ceil(position);
	vec3 pos_fract = fract(position);
	
	cellsMinimum = modulo(cellsMinimum, _period);
	cellsMaximum = modulo(cellsMaximum, _period);
	
	vec3 blur = smoothstep(0.0, 1.0, pos_fract);
	
	vec3 p_000 = random(vec3(cellsMinimum.x, cellsMinimum.y, cellsMinimum.z));
	vec3 p_100 = random(vec3(cellsMaximum.x, cellsMinimum.y, cellsMinimum.z));
	vec3 p_010 = random(vec3(cellsMinimum.x, cellsMaximum.y, cellsMinimum.z));
	vec3 p_110 = random(vec3(cellsMaximum.x, cellsMaximum.y, cellsMinimum.z));
	vec3 p_001 = random(vec3(cellsMinimum.x, cellsMinimum.y, cellsMaximum.z));
	vec3 p_101 = random(vec3(cellsMaximum.x, cellsMinimum.y, cellsMaximum.z));
	vec3 p_011 = random(vec3(cellsMinimum.x, cellsMaximum.y, cellsMaximum.z));
	vec3 p_111 = random(vec3(cellsMaximum.x, cellsMaximum.y, cellsMaximum.z));
	
	vec3 fraction = fract(position);
	
	return mix(mix( mix( dot( p_000, fraction - vec3(0, 0, 0) ),
                     dot( p_100, fraction - vec3(1, 0, 0) ), blur.x),
                mix( dot( p_010, fraction - vec3(0, 1, 0) ),
                     dot( p_110, fraction - vec3(1, 1, 0) ), blur.x), blur.y),
			mix( mix( dot( p_001, fraction - vec3(0, 0, 1) ),
                     dot( p_101, fraction - vec3(1, 0, 1) ), blur.x),
                mix( dot( p_011, fraction - vec3(0, 1, 1) ),
                     dot( p_111, fraction - vec3(1, 1, 1) ), blur.x), blur.y), blur.z) * 0.8 + 0.5;
}

void fragment() {
    vec2 uv = UV * 2.0 - 1.0;
	vec2 pixelated_uv = floor(uv / pixel_size) * pixel_size + (pixel_size * 0.5);
    
    float dis = distance(vec2(0.0, 0.0), pixelated_uv);
	//dis = length(uv);

    // Compute Z using the sphere equation
    float z = sqrt(radius * radius - pixelated_uv.x * pixelated_uv.x - pixelated_uv.y * pixelated_uv.y);
	
	vec3 position = vec3(pixelated_uv, z);
	
	float theta = float(-TIME/8.);
	vec3 rot_1 = vec3(cos(theta), 0.0, sin(theta));
	vec3 rot_2 = vec3(0.0, 1.0, 0.0);
	vec3 rot_3 = vec3(-sin(theta), 0.0, cos(theta));
	mat3 rot = mat3(rot_1, rot_2, rot_3);
	
	
	
	position *= rot;
    // Draw the circle 
	float noise = sampleLayeredNoise3d(position) + 0.5;
	position.z += TIME/10.0;
	position = position * 2.0 - 1.0;
	
	vec2 pixelated_uvW = floor(uv / (pixel_size / 10.)) * (pixel_size / 10.) + ((pixel_size / 10.) * 0.5);
    
	//dis = length(uv);

    // Compute Z using the sphere equation
    float zW = sqrt(radius * radius - pixelated_uvW.x * pixelated_uvW.x - pixelated_uvW.y * pixelated_uvW.y);
	vec3 positionWater = vec3(pixelated_uvW, zW);
	
	float thetaW = float(-TIME/8.);
	vec3 rot_1W = vec3(cos(thetaW), 0.0, sin(thetaW));
	vec3 rot_2W = vec3(0.0, 1.0, 0.0);
	vec3 rot_3W = vec3(-sin(thetaW), 0.0, cos(thetaW));
	mat3 rotW = mat3(rot_1W, rot_2W, rot_3W);
	positionWater *= rotW;
	positionWater.z += TIME/30.0;
	float noiseWater = perlinNoise3d(positionWater) + 0.5;
	
	float noiseFract = fract(noiseWater * 10.0);
	float pixelNoiseChange = fwidth(noiseFract);
	
	float heightLine = smoothstep(1.0-pixelNoiseChange, 1.0, noiseWater);
    heightLine += smoothstep(pixelNoiseChange, 0.0, noiseWater);
	if(noise < 0.2){
    	COLOR = vec4(0, 0.7, 0, 1);
	}
	else if(noise < 0.3){
    	COLOR = vec4(0.7, 0.9, 0, 1);
	}
	else if(noise < 0.5){
    	COLOR = vec4(0, 0.5, 0.6, 1);
	}
	else if(noise < 1.){
    	COLOR = vec4(0, 0, 0.75, 1);
	}
	
	float z2 = sqrt(radius2 * radius2 - pixelated_uv.x * pixelated_uv.x - pixelated_uv.y * pixelated_uv.y);
	
	
	float theta2 = float(-TIME/8.5);
	vec3 rot_12 = vec3(cos(theta2), 0.0, sin(theta2));
	vec3 rot_22 = vec3(0.0, 1.0, 0.0);
	vec3 rot_32 = vec3(-sin(theta2), 0.0, cos(theta2));
	mat3 rot2 = mat3(rot_12, rot_22, rot_32);
	vec3 position2 = vec3(pixelated_uv, z2);
	position2 *= rot2;
	position2.z += TIME/30.0;
	float noise2 = sampleLayeredNoise3d(position2) + 0.5;
	//noise2 = fract(noise2 * 6.0);
	if (noise2 > 0.6 && noise2 < 1.0){
		vec4 cloudColor = vec4(0.8, 0.8, 0.8, 0.7);
		COLOR += cloudColor;
	}
	//COLOR = vec4(noise, noise, noise, 1);
	if (dis > radius2) {
        COLOR = vec4(0.f); // Avoid distortion outside the circle
    }
	else if (dis > radius && noise2 <= 0.6) {
        COLOR = vec4(0.f); // Avoid distortion outside the circle
	}
}