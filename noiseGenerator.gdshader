shader_type canvas_item;

uniform float radius = 1.0;
//uniform float pixel_size = 0.1;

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
        noise = noise + perlinNoise1d(value * frequency + float(i) * 0.72354) * factor;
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
	
	int octaves = 3;
	float persistance = 0.4;
	float roughness = 3.0;
    for(int i=0; i<octaves; i++){
        noise = noise + perlinNoise3d(value * frequency + float(i) * 0.2354) * factor;
        factor *= persistance;
        frequency *= roughness;
    }

    return noise;
}

void fragment(){
	float pixel_size = 0.01;
	vec2 uv = UV * 2.0 - 1.0;
	uv = floor(uv / pixel_size) * pixel_size + (pixel_size * 0.5);

    float z = sqrt(radius * radius - uv.x * uv.x - uv.y * uv.y);
	//vec3 position = vec3(uv, z);
	float theta = float(-TIME/10.);
	vec3 rot_1 = vec3(cos(theta), 0.0, sin(theta));
	vec3 rot_2 = vec3(0.0, 1.0, 0.0);
	vec3 rot_3 = vec3(-sin(theta), 0.0, cos(theta));
	mat3 rot = mat3(rot_1, rot_2, rot_3);
	
	vec3 pos = vec3(uv, z);
	vec3 pos2 = pos;
	pos2.z += TIME / 20.0;
	
	float noise = sampleLayeredNoise3d(pos2) + 0.5;
	noise = fract(noise * 6.0);
	float pixelNoiseChange = fwidth(noise);
	
	float heightLine = smoothstep(1.0-pixelNoiseChange, 1.0, noise);
    heightLine += smoothstep(pixelNoiseChange, 0.0, noise);
	
	if (noise < 0.3){
		COLOR = vec4(0.8, 0.0, 0.0, 1.0);
	}
	else if (noise < 0.5){
		COLOR = vec4(0.8, 0.4, 0.0, 1.0);
	}
	else if (noise < 0.7){
		COLOR = vec4(0.8, 0.6, 0.0, 1.0);
	}
	else if (true && noise < 1.0){
		COLOR = vec4(0.8, 0.7, 0.0, 1.0);
	}
	float dist = distance(vec2(0.0, 0.0), uv);

	if (dist > radius){
		COLOR = vec4(0.0, 0.0, 0.0, 0.0);
	}
	//COLOR = vec4(vec3(noise), 1.0f);
}

/*
void layeredNoise2dfragment(){
	float pixel_size = 0.5;
	vec2 uv = UV * 10.0 - 5.0;
	vec2 value = uv / pixel_size;
	
	float noise = sampleLayeredNoise2d(value) + 0.5;
	
    COLOR = vec4(vec3(noise), 1.0); 
}
*/
/*
void layeredNoise1dfragment(){
	float pixel_size = 1.0;
	vec2 uv = UV * 10.0 - 5.0;
	float value = uv.x / pixel_size;
	
	float noise = sampleLayeredNoise1d(value);
	
	float dist = abs(noise - uv.y);
    float pixelHeight = fwidth(uv.y);
    float lineIntensity =  smoothstep(2.0f*pixelHeight, pixelHeight, dist);
    COLOR = vec4(mix(1, 0, lineIntensity)); 
}
*/
/*
void perlinNoise3dfragment(){
	float pixel_size = 0.5;
	vec2 uv = UV * 2.0 - 1.0;
    float z = sqrt(radius * radius - uv.x * uv.x - uv.y * uv.y);
	//vec3 position = vec3(uv, z);
	vec3 pos = vec3(uv / pixel_size, z / pixel_size);
	vec3 pos2 = pos;
	pos2.z -= TIME / 10.0;
	float noise = perlinNoise3d(pos2) + 0.5;
	noise = fract(noise * 6.0);
	float pixelNoiseChange = fwidth(noise);
	
	float heightLine = smoothstep(1.0-pixelNoiseChange, 1.0, noise);
    heightLine += smoothstep(pixelNoiseChange, 0.0, noise);
	COLOR = vec4(vec3(heightLine), 1.0f);
}
*/
/*

void perlinNoise2dfragment(){
	float pixel_size = 0.5;
	vec2 uv = UV * 10.0 - 5.0;
	vec2 value = uv / pixel_size;
	
	float noise = perlinNoise2d(value) + 0.5;
	
    COLOR = vec4(vec3(noise), 1.0); 
}
*/
/*

void perlinNoise1dfragment(){
	float pixel_size = 0.5;
	vec2 uv = UV * 10.0 - 5.0;
	float value = uv.x / pixel_size;
	
	float noise = perlinNoise1d(value);
	
	float dist = abs(noise - uv.y);
    float pixelHeight = fwidth(uv.y);
    float lineIntensity =  smoothstep(2.0f*pixelHeight, pixelHeight, dist);
    COLOR = vec4(mix(1, 0, lineIntensity)); 
}
*/
/*
void valueNoise3dfragment(){
	float pixel_size = 0.1;
	vec2 uv = UV * 2.0 - 1.0;
    float z = sqrt(radius * radius - uv.x * uv.x - uv.y * uv.y);
	//vec3 position = vec3(uv, z);
	vec3 pos = vec3(uv / pixel_size, z / pixel_size);
	vec3 noise = ValueNoise3d(pos);
	COLOR = vec4(noise, 1.0f);
}
*/
/*
void valueNoise2dfragment(){
	float pixel_size = 0.5;
	vec2 uv = UV * 16.0 - 8.0;
	vec2 pos = uv / pixel_size;
	float noise = ValueNoise2d(pos);
	COLOR = vec4(vec3(noise), 1.0f);
}
*/

/*
void valueNoise1dfragment(){
	float pixel_size = 0.5;
	vec2 uv = UV * 16.0 - 8.0;
	//vec2 pixelated_uv = floor(uv / pixel_size) * pixel_size + (pixel_size * 0.5);
	
    // Compute Z using the sphere equation
    //float z = sqrt(radius * radius - uv.x * uv.x - uv.y * uv.y);
	
	//vec3 position = vec3(uv, z);
	float previousCell = floor(uv.x / pixel_size);
	float nextCell = ceil(uv.x / pixel_size);
	float previousCellNoise = rand1dTo1d(previousCell, 0.546);
	float nextCellNoise = rand1dTo1d(nextCell, 0.546);
	float noise = mix(previousCellNoise, nextCellNoise, easeInOut(fract(uv.x / pixel_size)));
	float dist = abs(noise - uv.y);
	float pixelHeight = fwidth(uv.y);
    float value = smoothstep(0, pixelHeight, dist);
	COLOR = vec4(value, value, value, 1.0f);
}
*/
/*
void fragment() {
	vec2 uv = UV * 2.0 - 1.0;
	vec2 pixelated_uv = floor(uv / pixel_size) * pixel_size + (pixel_size * 0.5);
    
    float dis = distance(vec2(0.0, 0.0), pixelated_uv);
	//dis = length(uv);

    // Compute Z using the sphere equation
    float z = sqrt(radius * radius - pixelated_uv.x * pixelated_uv.x - pixelated_uv.y * pixelated_uv.y);
	
	vec3 position = vec3(pixelated_uv, z);
	
	float prevPos = floor(UV.x / pixel_size);
	float nextPos = ceil(UV.x / pixel_size);
	prevPos = rand1dTo1d(prevPos, 3.9812);
	nextPos = rand1dTo1d(nextPos, 3.9812);
	float noise = mix(prevPos, nextPos, fract(UV.x / pixel_size));
	float dist = abs(noise - UV.y);
	float pixelHeight = fwidth(UV.y);
	float lineIntensity = smoothstep(0, pixelHeight, dist);
	COLOR = vec4(lineIntensity, lineIntensity, lineIntensity, 1.0f);
}
*/

//void light() {
	// Called for every pixel for every light affecting the CanvasItem.
	// Uncomment to replace the default light processing function with this one.
//}
