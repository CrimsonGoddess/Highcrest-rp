import {
    OrthographicCamera,
    Scene,
    WebGLRenderTarget,
    LinearFilter,
    NearestFilter,
    RGBAFormat,
    UnsignedByteType,
    CfxTexture,
    ShaderMaterial,
    PlaneGeometry,
    Mesh,
    WebGLRenderer
} from '@citizenfx/three';

class ScreenshotTool {
    renderer: any;
    rtTexture: any;
    sceneRTT: any;
    cameraRTT: any;
    material: any;
    takeNext: boolean = false;
    currentConfig: any = null;
    currentSrc: number | null = null;

    init() {
        console.log("ScreenshotTool initialized!");
        if (!window.invokeNative) {
            console.log("Not in FiveM environment.");
        }

        const cameraRTT: any = new OrthographicCamera( window.innerWidth / -2, window.innerWidth / 2, window.innerHeight / 2, window.innerHeight / -2, -10000, 10000 );
        cameraRTT.position.z = 100;

        const sceneRTT: any = new Scene();

        const rtTexture = new WebGLRenderTarget( window.innerWidth, window.innerHeight, { minFilter: LinearFilter, magFilter: NearestFilter, format: RGBAFormat, type: UnsignedByteType } );
        const gameTexture: any = new CfxTexture( );
        gameTexture.needsUpdate = true;

        const material = new ShaderMaterial( {
            uniforms: { "tDiffuse": { value: gameTexture } },
            vertexShader: `
			varying vec2 vUv;
			void main() {
				vUv = vec2(uv.x, 1.0-uv.y);
				gl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );
			}
            `,
            fragmentShader: `
			varying vec2 vUv;
			uniform sampler2D tDiffuse;
			void main() {
				gl_FragColor = texture2D( tDiffuse, vUv );
			}
            `
        } );
        this.material = material;

        const plane = new PlaneGeometry( window.innerWidth, window.innerHeight );
        const quad: any = new Mesh( plane, material );
        quad.position.z = -100;
        sceneRTT.add( quad );

        const renderer = new WebGLRenderer();
        renderer.setPixelRatio( window.devicePixelRatio );
        renderer.setSize( window.innerWidth, window.innerHeight );
        renderer.autoClear = false;

        document.body.appendChild(renderer.domElement);
        renderer.domElement.style.display = 'none';

        this.renderer = renderer;
        this.rtTexture = rtTexture;
        this.sceneRTT = sceneRTT;
        this.cameraRTT = cameraRTT;
        
        window.addEventListener('message', (event) => {
            if (event.data.action === "takeScreenshot") {
                console.log("Received takeScreenshot message with config:", event.data.config);
                this.currentConfig = event.data.config;
                this.takeNext = true;
                this.currentSrc = event.data.src;
            }
        });
        
        const animate = () => {
            requestAnimationFrame(animate);
            this.renderer.clear();
            this.renderer.render(this.sceneRTT, this.cameraRTT, this.rtTexture, true);

            if (this.takeNext && this.currentConfig && this.currentSrc) {
                this.takeNext = false;
                this.takeP(this.currentConfig, this.currentSrc);
                this.currentConfig = null;
                this.currentSrc = null;
            }
        };
        requestAnimationFrame(animate);
    }
    
    takeP(config: any, src: number) {
        console.log("Taking picture...");
        const width = window.innerWidth;
        const height = window.innerHeight;
        const read = new Uint8Array(width * height * 4);
        
        this.renderer.readRenderTargetPixels(this.rtTexture, 0, 0, width, height, read);
        
        const canvas = document.createElement('canvas');
        canvas.width = width;
        canvas.height = height;
        const d = new Uint8ClampedArray(read.buffer);
        const cxt = canvas.getContext('2d');
        if (!cxt) return;
        
        cxt.putImageData(new ImageData(d, width, height), 0, 0);

        const imageURL = canvas.toDataURL('image/jpeg', 0.45);
        
        fetch('https://' + GetParentResourceName() + '/uploadScreenshot', {
            method: 'POST',
            body: JSON.stringify({ 
                base64: imageURL,
                config: config,
                src: src
            })
        });
    }
}

new ScreenshotTool().init();
