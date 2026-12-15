import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath
import ThreeTextures

/// The volume ray-march shader definition for volume rendering.
///
/// ```js
/// const material = new ShaderMaterial( VolumeRenderShader1 );
/// ```
///
/// ```swift
/// let material = ShaderMaterial(parameters: .init(vertexShader: VolumeRenderShader1().vertexShader, fragmentShader: VolumeRenderShader1().fragmentShader, uniforms: VolumeRenderShader1().uniforms))
/// ```
@MainActor
public struct VolumeRenderShader1: Sendable {
    public var name: String
    public var uniforms: [String: Uniform]
    public var vertexShader: String
    public var fragmentShader: String

    public init(
        name: String = "VolumeRenderShader1",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = VolumeRenderShader1.defaultVertexShader,
        fragmentShader: String = VolumeRenderShader1.defaultFragmentShader,
    ) {
        self.name = name
        self.uniforms =
            uniforms ?? [
                "u_size": Uniform(Vector3(1, 1, 1)),
                "u_renderstyle": Uniform(CGFloat(0)),
                "u_renderthreshold": Uniform(CGFloat(0.5)),
                "u_clim": Uniform(Vector2(1, 1)),
                "u_data": Uniform(Texture()),
                "u_cmdata": Uniform(Texture()),
            ]
        self.vertexShader = vertexShader
        self.fragmentShader = fragmentShader
    }

    public static let defaultVertexShader = #"""
        varying vec3 v_position;
        		varying vec3 v_cameraInObj;
        		varying vec3 v_viewDirInObj;

        		void main() {
        				vec4 position4 = vec4(position, 1.0);

        				v_position = position;

        				
        				
        				
        				
        				v_cameraInObj = (inverse(modelMatrix) * vec4(cameraPosition, 1.0)).xyz;
        				v_viewDirInObj = (inverse(modelViewMatrix) * vec4(0.0, 0.0, -1.0, 0.0)).xyz;

        				gl_Position = projectionMatrix * modelViewMatrix * position4;
        		}
        """#

    public static let defaultFragmentShader = #"""
        precision highp float;
        				precision mediump sampler3D;

        				uniform vec3 u_size;
        				uniform int u_renderstyle;
        				uniform float u_renderthreshold;
        				uniform vec2 u_clim;

        				uniform sampler3D u_data;
        				uniform sampler2D u_cmdata;

        				varying vec3 v_position;
        				varying vec3 v_cameraInObj;
        				varying vec3 v_viewDirInObj;

        				
        				const int MAX_STEPS = 887;	
        				const int REFINEMENT_STEPS = 4;
        				const float relative_step_size = 1.0;
        				const vec4 ambient_color = vec4(0.2, 0.4, 0.2, 1.0);
        				const vec4 diffuse_color = vec4(0.8, 0.2, 0.2, 1.0);
        				const vec4 specular_color = vec4(1.0, 1.0, 1.0, 1.0);
        				const float shininess = 40.0;

        				void cast_mip(vec3 start_loc, vec3 step, int nsteps, vec3 view_ray);
        				void cast_iso(vec3 start_loc, vec3 step, int nsteps, vec3 view_ray);

        				float sample1(vec3 texcoords);
        				vec4 apply_colormap(float val);
        				vec4 add_lighting(float val, vec3 loc, vec3 step, vec3 view_ray);


        				void main() {
        						
        						
        						
        						
        						vec3 view_ray = isOrthographic
        								? normalize(-v_viewDirInObj)
        								: normalize(v_cameraInObj - v_position);

        						
        						
        						
        						vec3 t1 = (vec3(-0.5) - v_position) / view_ray;
        						vec3 t2 = (u_size - vec3(0.5) - v_position) / view_ray;
        						vec3 tmax = max(t1, t2);
        						float distance = min(min(tmax.x, tmax.y), tmax.z);

        						
        						int nsteps = int(distance / relative_step_size + 0.5);
        						if ( nsteps < 1 )
        								discard;

        						
        						vec3 front = v_position + view_ray * distance;
        						vec3 step = ((v_position - front) / u_size) / float(nsteps);
        						vec3 start_loc = front / u_size;

        						
        						
        						
        						

        						if (u_renderstyle == 0)
        								cast_mip(start_loc, step, nsteps, view_ray);
        						else if (u_renderstyle == 1)
        								cast_iso(start_loc, step, nsteps, view_ray);

        						if (gl_FragColor.a < 0.05)
        								discard;
        				}


        				float sample1(vec3 texcoords) {
        						
        						return texture(u_data, texcoords.xyz).r;
        				}


        				vec4 apply_colormap(float val) {
        						val = (val - u_clim[0]) / (u_clim[1] - u_clim[0]);
        						float n = float(textureSize(u_cmdata, 0).x); 
        						val = (val * (n - 1.0) + 0.5) / n;
        						return texture2D(u_cmdata, vec2(val, 0.5));
        				}


        				void cast_mip(vec3 start_loc, vec3 step, int nsteps, vec3 view_ray) {

        						float max_val = -1e6;
        						int max_i = 100;
        						vec3 loc = start_loc;

        						
        						
        						
        						for (int iter=0; iter<MAX_STEPS; iter++) {
        								if (iter >= nsteps)
        										break;
        								
        								float val = sample1(loc);
        								
        								if (val > max_val) {
        										max_val = val;
        										max_i = iter;
        								}
        								
        								loc += step;
        						}

        						
        						vec3 iloc = start_loc + step * (float(max_i) - 0.5);
        						vec3 istep = step / float(REFINEMENT_STEPS);
        						for (int i=0; i<REFINEMENT_STEPS; i++) {
        								max_val = max(max_val, sample1(iloc));
        								iloc += istep;
        						}

        						
        						gl_FragColor = apply_colormap(max_val);
        				}


        				void cast_iso(vec3 start_loc, vec3 step, int nsteps, vec3 view_ray) {

        						gl_FragColor = vec4(0.0);	
        						vec4 color3 = vec4(0.0);	
        						vec3 dstep = 1.5 / u_size;	
        						vec3 loc = start_loc;

        						float low_threshold = u_renderthreshold - 0.02 * (u_clim[1] - u_clim[0]);

        						
        						
        						
        						for (int iter=0; iter<MAX_STEPS; iter++) {
        								if (iter >= nsteps)
        										break;

        								
        								float val = sample1(loc);

        								if (val > low_threshold) {
        										
        										vec3 iloc = loc - 0.5 * step;
        										vec3 istep = step / float(REFINEMENT_STEPS);
        										for (int i=0; i<REFINEMENT_STEPS; i++) {
        												val = sample1(iloc);
        												if (val > u_renderthreshold) {
        														gl_FragColor = add_lighting(val, iloc, dstep, view_ray);
        														return;
        												}
        												iloc += istep;
        										}
        								}

        								
        								loc += step;
        						}
        				}


        				vec4 add_lighting(float val, vec3 loc, vec3 step, vec3 view_ray)
        				{
        					

        						
        						vec3 V = normalize(view_ray);

        						
        						vec3 N;
        						float val1, val2;
        						val1 = sample1(loc + vec3(-step[0], 0.0, 0.0));
        						val2 = sample1(loc + vec3(+step[0], 0.0, 0.0));
        						N[0] = val1 - val2;
        						val = max(max(val1, val2), val);
        						val1 = sample1(loc + vec3(0.0, -step[1], 0.0));
        						val2 = sample1(loc + vec3(0.0, +step[1], 0.0));
        						N[1] = val1 - val2;
        						val = max(max(val1, val2), val);
        						val1 = sample1(loc + vec3(0.0, 0.0, -step[2]));
        						val2 = sample1(loc + vec3(0.0, 0.0, +step[2]));
        						N[2] = val1 - val2;
        						val = max(max(val1, val2), val);

        						float gm = length(N); 
        						N = normalize(N);

        						
        						float Nselect = float(dot(N, V) > 0.0);
        						N = (2.0 * Nselect - 1.0) * N;	

        						
        						vec4 ambient_color = vec4(0.0, 0.0, 0.0, 0.0);
        						vec4 diffuse_color = vec4(0.0, 0.0, 0.0, 0.0);
        						vec4 specular_color = vec4(0.0, 0.0, 0.0, 0.0);

        						
        						for (int i=0; i<1; i++)
        						{
        								 
        								vec3 L = normalize(view_ray);	
        								float lightEnabled = float( length(L) > 0.0 );
        								L = normalize(L + (1.0 - lightEnabled));

        								
        								float lambertTerm = clamp(dot(N, L), 0.0, 1.0);
        								vec3 H = normalize(L+V); 
        								float specularTerm = pow(max(dot(H, N), 0.0), shininess);

        								
        								float mask1 = lightEnabled;

        								
        								ambient_color +=	mask1 * ambient_color;	
        								diffuse_color +=	mask1 * lambertTerm;
        								specular_color += mask1 * specularTerm * specular_color;
        						}

        						
        						vec4 final_color;
        						vec4 color = apply_colormap(val);
        						final_color = color * (ambient_color + diffuse_color) + specular_color;
        						final_color.a = color.a;
        						return final_color;
        				}
        """#

    public var shader: ShaderPass.Shader {
        ShaderPass.Shader(name: name, uniforms: uniforms, vertexShader: vertexShader, fragmentShader: fragmentShader)
    }
}
