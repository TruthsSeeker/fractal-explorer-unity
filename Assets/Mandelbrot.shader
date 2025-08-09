Shader "Explorer/Mandelbrot"
{
    Properties
    {
        _MainTex ("Texture", 2D) = "white" {}
        _Area("Area", vector) = (0, 0, 4, 4)
        _Angle("Angle", range(-3.14159, 3.14159)) = 0
    }
    SubShader
    {
        // No culling or depth
        Cull Off ZWrite Off ZTest Always

        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            #include "UnityCG.cginc"

            struct appdata
            {
                float4 vertex : POSITION;
                float2 uv : TEXCOORD0;
            };

            struct v2f
            {
                float2 uv : TEXCOORD0;
                float4 vertex : SV_POSITION;
            };

            v2f vert (appdata v)
            {
                v2f o;
                o.vertex = UnityObjectToClipPos(v.vertex);
                o.uv = v.uv;
                return o;
            }

            sampler2D _MainTex;
            float4 _Area;
            float _Angle;

            float2 rot(float2 p, float2 pivot, float a) {
                float s = sin(a);
                float c = cos(a);

                p -= pivot;
                p = float2(p.x*c - p.y*s, p.x*s+p.y*c);
                p += pivot;

                return p;
            }

            fixed4 color(float i) {
                if (i == 0) { 
                    return 0; 
                }

                float hp;
                hp =  i / 100;

                float x = 1 - abs((hp % 2) - 1);
                if (hp <= 1) {
                    return fixed4(x, 0, 0, 1);
                } else if (hp <= 2) {
                    return fixed4(x, 1, 0, 1);
                } else if (hp <= 3) {
                    return fixed4(0, 1, x, 1);
                } else if (hp <= 4) {
                    return fixed4(0, x, 1, 1);
                } else if (hp <= 5) {
                    return fixed4(x, 0, 1, 1);
                }

                return fixed4(0, 0, 0, 1);
            }

            fixed4 frag (v2f i) : SV_Target
            {
                float2 c = _Area.xy + (i.uv - .5)*_Area.zw;
                c = rot(c, _Area.xy, _Angle);
                float2 z;
                float iter;
                for (iter = 0; iter < 600; iter++) {
                    z = float2(z.x*z.x-z.y*z.y, 2*z.x*z.y) + c;
                    if (length(z) > 2) break;
                }
                
                return color(iter);
            }
            ENDCG
        }
    }
}
