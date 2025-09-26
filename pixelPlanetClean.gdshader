shader_type canvas_item;

uniform float radiusClouds = 1.0;
uniform float radiusPlanet = 0.95;
uniform float cellSizeSurface = 0.01;
//Random method to sample 1D noise from a 3D point
float rand3dTo1d(vec3 value, vec3 seedVector, float seedScalar){
	//We use a sin function to clamp between -1 and 1
    vec3 smallValue = sin(value);
	//We then dot multiply by the "seed vector" to go pseudorandomly from 3D space to 1D
    float random = dot(smallValue, seedVector);
	//We use sin function again to clamp and prevent overload. Then we multiply by large number
	//Finally we take the fractional part of this operation and we have a number between 0 and 1
    random = fract(sin(random) * seedScalar); //seed = 143758.5453
    return random;
}

//Random method to sample 3D noise from a 3D point
vec3 rand3dTo3d(vec3 value){
	//Simple as grouping together 3 sampling methods at 1D space to create 3D space
    return vec3(
        rand3dTo1d(value, vec3(12.989, 78.233, 37.719), 143758.5453),
        rand3dTo1d(value, vec3(39.346, 11.135, 83.155), 143758.5453),
        rand3dTo1d(value, vec3(73.156, 52.235, 09.151), 143758.5453)
    );
}

//Method to smooth interpolation into an exponential function
float easeIn(float interpolator){
	return interpolator * interpolator;
}

//Method to smooth interpolation out to the complementary of an exponential easeIn
float easeOut(float interpolator){
    return 1.0 - easeIn(1.0 - interpolator);
}

//This method couples easeIn and easeOut to enable cells to smoothly transition 
//values from one to the next, and thus obtaining a continuous function.
float easeInOut(float interpolator){
    float easeInValue = easeIn(interpolator);
    float easeOutValue = easeOut(interpolator);
    return mix(easeInValue, easeOutValue, interpolator);
}

//This method pairs all other auxiliary methods to sample 3D perlin noise from a 3D point
float perlinNoise3d(vec3 value){
	//We take the fractionary part of the point to map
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

float phongLight(vec3 value, vec3 normal, vec3 lightPos){
	
}

void fragment() {
    vec2 uv = UV * 2.0 - 1.0;
	vec2 pixelatedUV = floor(uv / cellSizeSurface) * cellSizeSurface + (cellSizeSurface * 0.5);
    
    float dis = distance(vec2(0.0, 0.0), pixelatedUV);
	//dis = length(uv);

    // Compute Z using the sphere equation
    float z = sqrt(radiusPlanet * radiusPlanet - pixelatedUV.x * pixelatedUV.x - pixelatedUV.y * pixelatedUV.y);
	
	vec3 position = vec3(pixelatedUV, z);
	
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
	
	float zClouds = sqrt(radiusClouds * radiusClouds - pixelatedUV.x * pixelatedUV.x - pixelatedUV.y * pixelatedUV.y);
	
	float thetaClouds = float(-TIME/8.5);
	vec3 rot12 = vec3(cos(thetaClouds), 0.0, sin(thetaClouds));
	vec3 rot22 = vec3(0.0, 1.0, 0.0);
	vec3 rot32 = vec3(-sin(thetaClouds), 0.0, cos(thetaClouds));
	mat3 rotClouds = mat3(rot12, rot22, rot32);
	vec3 positionClouds = vec3(pixelatedUV, zClouds);
	positionClouds *= rotClouds;
	positionClouds.z += TIME/30.0;
	float noiseClouds = sampleLayeredNoise3d(positionClouds) + 0.5;
	//noise2 = fract(noise2 * 6.0);
	if (noiseClouds > 0.6 && noiseClouds < 1.0){
		vec4 cloudColor = vec4(0.8, 0.8, 0.8, 0.7);
		COLOR += cloudColor;
	}
	//COLOR = vec4(noise, noise, noise, 1);
	if (dis > radiusClouds) {
        COLOR = vec4(0.f); // Avoid distortion outside the circle
    }
	else if (dis > radiusPlanet && noiseClouds <= 0.6) {
        COLOR = vec4(0.f); // Avoid distortion outside the circle
	}
}