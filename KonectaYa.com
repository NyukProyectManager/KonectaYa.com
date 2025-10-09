<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width,initial-scale=1" />
  <title>KontactoYa - Futurista</title>
  <style>
    /* RESET Y CONFIGURACIÓN GLOBAL */
    *{box-sizing:border-box;margin:0;padding:0}
html, body {
  height: 100%;
  font-family: Inter, Poppins, sans-serif;
  background-size: cover;
  color: #f700ff;
  overflow-x: hidden;
  position: relative;
  z-index: 0;
}

/* Overlay oscuro + blur futurista */
html::before, body::before {
  content: "";
  position: fixed;
  inset: 0;
  background: rgba(0, 0, 0, 0.55); /* oscurece la imagen */
  backdrop-filter: blur(3px);      /* difumina */
  z-index: -1; /* queda detrás del contenido */
}

    #bg-video {
  position: fixed;
  top: 0;
  left: 0;
  min-width: 100%;
  min-height: 100%;
  object-fit: cover;   /* el video se ajusta */
  z-index: -1;         /* detrás del contenido */
  filter: brightness(0.6) blur(2px); /* oscurecer + difuminar */
}

    /* Contenedor para el fondo animado de Three.js */
    #three-container{position:fixed;inset:0;z-index:-2}

    /* Canvas para partículas de colores */
    canvas#particles{position:fixed;inset:0;z-index:-3;pointer-events:none}

    /* Barra de navegación superior */
    nav{
      position:relative;z-index:20;
      margin:20px auto;
      width:92%;max-width:1200px;
      background:rgba(255,255,255,0.03); /* Transparente con blur */
      backdrop-filter:blur(6px);
      border-radius:50px;
      padding:14px 24px;
      display:flex;align-items:center;justify-content:space-between
    }
    nav h2{font-weight:700;letter-spacing:0.6px}
    nav ul{display:flex;gap:20px;list-style:none}
    nav a{color:#ddd;text-decoration:none;font-weight:500;cursor:pointer}
    nav a:hover{color:#ff33cc}

    /* HERO (sección principal de bienvenida) */
    .hero{
      position:relative;z-index:10;
      padding:110px 24px 60px;
      text-align:center;
      max-width:1100px;
      margin:0 auto
    }
    .hero h1{
      font-size:4rem;margin-bottom:6px;line-height:1;font-weight:800;
      background:linear-gradient(90deg,#ff00cc,#6b2bff,#00ccff); /* Degradado en el texto */
      -webkit-background-clip:text;
      -webkit-text-fill-color:transparent;
      letter-spacing:1px
    }
      .hero p{color:#cfc7df;max-width:780px;margin:18px auto 28px;font-size:1.05rem}

    /* Contenedor de botones principales */
    .hero .btns{
      display:flex;gap:16px;justify-content:center;flex-wrap:wrap
    }

    /* CUADRO DIFUMINADO BAJO "Somos KontactoYa" */
    .cta-box {
      margin: 30px auto 0;
      width: 92%;
      max-width: 900px;
      background: rgba(255,255,255,0.03); /* mismo estilo del nav */
      backdrop-filter: blur(6px);
      border-radius: 30px;
      padding: 24px 28px;
      text-align: center;
      box-shadow: 0 4px 25px rgba(0,0,0,0.25);
    }
    .cta-box p {
      font-size: 1.2rem;
      margin-bottom: 18px;
      color: #ddd;
    }

    /* BOTONES 3D NEÓN CRISTALIZADOS */
    .btn-neon-3d {
      position: relative;
      display: inline-block;
      padding: 18px 48px;
      font-size: 1.1rem;
      font-weight: 700;
      color: #fff;
      border: none;
      border-radius: 32px;
      background: rgba(40,20,60,0.22); /* Transparencia con efecto cristal */
      box-shadow: 0 12px 32px #40008044, 0 2px 12px #ff00cc44, 0 0 0 2px #fff2 inset;
      backdrop-filter: blur(10px);
      overflow: hidden;
      cursor: pointer;
      transition: transform 0.25s cubic-bezier(.45,.8,.55,1.45), box-shadow 0.25s;
      text-shadow: 0 0 8px #ff00cc, 0 0 18px #00ccff;
      border: 2px solid #ff00cc88;
      z-index: 1;
      margin: 10px;
    }
    .btn-neon-3d:hover {
      transform: translateY(-3px) scale(1.08) rotateZ(-1deg);
      box-shadow: 0 20px 54px #ff00cc66, 0 4px 20px #00ccffaa, 0 0 0 4px #fff4 inset;
      border-color: #00ccff;
    }

    /* Aura circular animada alrededor del botón */
    .btn-neon-3d .aura {
      position: absolute;
      top: 50%; left: 50%;
      width: 160px; height: 160px;
      border-radius: 50%;
      background: radial-gradient(circle, rgba(255,0,204,0.25) 0%, rgba(0,204,255,0.12) 100%);
      filter: blur(18px);
      transform: translate(-50%,-50%) scale(1.2);
      pointer-events: none;
      animation: moveAura 2.4s infinite linear;
      z-index: -1;
      mix-blend-mode: lighten;
    }

    /* Animación del aura */
    @keyframes moveAura {
      0% { transform: translate(-50%,-50%) scale(1.2) rotate(0deg);}
      50%{ transform: translate(-52%,-48%) scale(1.29) rotate(12deg);}
      80%{ transform: translate(-47%,-52%) scale(1.13) rotate(-7deg);}
      100%{ transform: translate(-50%,-50%) scale(1.2) rotate(0deg);}
    }

    /* Estela de partículas que sigue el cursor sobre los botones */
    .btn-neon-3d .trail {
      position: absolute;
      pointer-events: none;
      border-radius: 50%;
      z-index: 2;
      mix-blend-mode: lighten;
      animation: fadeTrailBtn 0.8s linear forwards;
    }
    @keyframes fadeTrailBtn {
      0% {opacity:0.9;}
      70%{opacity:0.2;}
      100%{opacity:0;}
    }

    /* SECCIONES SECUNDARIAS (Nosotros, Empresa, Asesor) */
    .section{
      display:none;
      max-width:900px;
      margin:40px auto;
      padding:36px 20px;
      background:rgba(255,255,255,0.018);
      border-radius:12px;
      backdrop-filter:blur(4px);
      box-shadow:inset 0 0 40px rgba(0,0,0,0.25)
    }
    .section.active{display:block;animation:ap .6s ease}
    .section h2{font-size:1.6rem;margin-bottom:12px}
    .section p{color:#d2cfe0;line-height:1.6}

    /* Animación de aparición */
    @keyframes ap{from{opacity:0;transform:translateY(8px)}to{opacity:1;transform:none}}

    /* FOOTER */
    footer{
      position:relative;z-index:10;
      text-align:center;
      padding:36px 12px;
      color:#999;font-size:.9rem
    }

    /* RESPONSIVE (pantallas pequeñas) */
    @media(max-width:600px){
      .hero h1{font-size:2.1rem}
      nav{padding:12px}
      .btn-neon-3d{padding:12px 22px;font-size:.97rem;}
    }
  </style>
</head>
<body>
<div id="fondo-dinamico"></div>
<script>
  // Solo cambia aquí el nombre según lo que desees
  const fondoActual = "fondo2.mp4"; // O "fondo2.mp4"

  function setFondoDinamico(nombre) {
    const cont = document.getElementById("fondo-dinamico");
    cont.innerHTML = "";
    const ext = nombre.split('.').pop().toLowerCase();

    if (["mp4", "webm", "ogg"].includes(ext)) {
      // Si es video
      const video = document.createElement("video");
      video.id = "bg-fondo";
      video.autoplay = true;
      video.muted = true;
      video.loop = true;
      video.playsInline = true;
      video.style.cssText = "position:fixed;top:0;left:0;width:100vw;height:100vh;object-fit:cover;z-index:-2;filter:brightness(0.6) blur(2px);";
      video.innerHTML = `<source src="${nombre}" type="video/${ext}">Tu navegador no soporta videos de fondo.`;
      cont.appendChild(video);
    } else {
      // Si es imagen
      const img = document.createElement("img");
      img.id = "bg-fondo";
      img.src = nombre;
      img.alt = "Fondo";
      img.style.cssText = "position:fixed;top:0;left:0;width:100vw;height:100vh;object-fit:cover;z-index:-2;filter:brightness(0.6) blur(2px);";
      cont.appendChild(img);
    }
  }

  setFondoDinamico(fondoActual);
</script>
  

  <!-- Contenedor Three.js (fondo líquido animado) -->
  <div id="three-container"></div>
  <!-- Canvas partículas flotantes -->
  <canvas id="particles"></canvas>

  <!-- NAVBAR -->
<nav>
  <h2>KontactoYa</h2>
  <ul>
    <li><a href="#" onclick="mostrarHero()">Inicio</a></li>
    <li><a href="#" onclick="mostrar('nosotros')">Nosotros</a></li>
    <li><a href="#">Servicios</a></li>
    <li><a href="#">Clientes</a></li>
    <li><a href="#">Proceso</a></li>
    <li><a href="#" onclick="mostrar('empresa')">Contáctanos</a></li>
  </ul>
</nav>

  <!-- HERO principal -->
     <div class="cta-box">
  <header class="hero" id="hero">
    <h1>Somos KontactoYa</h1>
    <p>En KontactoYa cada cliente confía, cada asesor brilla y cada venta marca la diferencia. ⭐👩‍💼🚀</p>
    <div class="btns">
      <button class="btn-neon-3d" onclick="mostrar('empresa')">
        🚀 Contrátanos
        <span class="aura"></span>
      </button>
      <button class="btn-neon-3d" onclick="mostrar('asesor')">
        🔥 Trabaja con nosotros
        <span class="aura"></span>
      </button>
    </div>
  </header>

  <!-- SECCIÓN NOSOTROS -->
  <section id="nosotros" class="section" aria-hidden="true">
    <h2>❓ ¿Quiénes somos?</h2>
    <p>
      <!-- Texto descriptivo -->
<h2>⭐ Nosotros – KontactoYa ⭐</h2>
<p>
  En KontactoYa creemos que cada llamada es una oportunidad para crear valor. Somos una empresa de contact center moderna y estratégica, enfocada en brindar soluciones integrales de ventas, atención y fidelización de clientes para marcas que buscan crecer y destacar en el mercado.
</p>
<p>
  Nuestro propósito es conectar empresas con sus clientes de forma efectiva, asegurando experiencias positivas que se traduzcan en confianza, lealtad y más ventas.
</p>

<h3>🚀 ¿Qué nos hace diferentes?</h3>
<p>
  👩‍💼 <b>Asesores activos y proactivos:</b> Nuestro equipo está conformado por personas competitivas, con hambre de ventas y pasión por superar metas.<br>
  📊 <b>Calidad garantizada:</b> Implementamos auditorías diarias que aseguran que cada llamada se atienda con profesionalismo, rapidez y efectividad.<br>
  ⚡ <b>Áreas especializadas:</b> Contamos con unidades de ventas, postventa, fidelización y control de calidad, que trabajan en conjunto para que cada cliente viva una experiencia completa y satisfactoria.<br>
  🌎 <b>Adaptabilidad:</b> Diseñamos soluciones personalizadas para cada empresa, sin importar el sector: telecomunicaciones, servicios financieros, energía, retail y más.<br>
  🔥 <b>Ambiente competitivo y motivador:</b> Creamos una cultura de trabajo en la que nuestros asesores se sienten motivados, reconocidos y siempre listos para dar lo mejor.
</p>

<h3>📞 Nuestra misión</h3>
<p>
  Impulsar a las empresas a alcanzar más clientes y cerrar más ventas a través de un servicio de atención ágil, humano y de calidad.
</p>

<h3>🌟 Nuestra visión</h3>
<p>
  Ser reconocidos como un call center líder en Latinoamérica, capaz de transformar la manera en que las marcas se comunican con sus clientes, combinando innovación, talento humano y resultados reales.
</p>

<p>
  En KontactoYa no somos solo un call center…<br>
  👉 <b>Somos el puente entre tu empresa y el éxito de tus clientes. 🚀</b>
</p>

    </p>
  </section>

  <!-- SECCIÓN EMPRESA -->
  <section id="empresa" class="section" aria-hidden="true">
    <h2>📞 KontactoYa: Tu aliado estratégico en atención y ventas 📞</h2>
    <p>
      <!-- Texto descriptivo empresa -->
      <!-- Texto descriptivo empresa -->
<p>🚀 Nosotros – KontactoYa 🚀</p>
<p>
  En KontactoYa 💡 no solo atendemos llamadas, creamos conexiones poderosas que generan ventas, fidelizan clientes y hacen crecer tu marca. Somos un call center moderno, dinámico y 100% orientado a resultados.
</p>
<p>
  👩‍💼 Nuestro equipo de asesores activos, competitivos y proactivos está listo para representar tu empresa con energía, compromiso y excelencia.<br>
  📊 Con auditorías diarias, aseguramos la máxima calidad en cada interacción.<br>
  ⚡ Nuestras áreas especializadas (ventas, postventa, fidelización y calidad) trabajan en conjunto para que tu negocio siempre brille frente a los clientes.<br>
  💼 Nos adaptamos a cada marca, ofreciendo soluciones ágiles, efectivas y medibles.
</p>
<p>
  ✨ En KontactoYa no prometemos… cumplimos. Transformamos cada llamada en una oportunidad de venta y satisfacción.
</p>
<p>
  👉 Si buscas un aliado estratégico para llevar tu atención al cliente y tus ventas al siguiente nivel…<br>
  ¡KontactoYa es tu mejor decisión! 🔥📞
</p>
    </p>
    <div style="text-align:center;margin-top:18px">
<a class="btn-neon-3d" href="contacto-empresa.html">
  ⭐ Solicitar información ⭐
  <span class="aura"></span>
</a>
    </div>
  </section>

  <!-- SECCIÓN ASESOR -->
  <section id="asesor" class="section" aria-hidden="true">
    <h2>🚀 Únete a KontactoYa y conquista tus metas 🚀</h2>
    <p>
      <!-- Texto reclutamiento -->
      <!-- Texto reclutamiento -->
<h2>✨ Donde los mejores asesores brillan con logros reales ✨</h2>
<p>
  En KontactoYa sabemos que el éxito se construye con personas competitivas, apasionadas y decididas. Buscamos asesores con verdadera hambre de ventas y dinero, que quieran crecer en un entorno donde cada esfuerzo es visto y recompensado.
</p>

<h3>🎯 Lo que ofrecemos:</h3>
<ul>
  <li>💼 <b>Sueldo base competitivo</b> + comisiones escalonadas ilimitadas, para que cuanto más vendes, más ganas.</li>
  <li>💡 <b>Capacitación constante</b> — cursos, talleres y certificaciones que realmente amplían tu perfil profesional.</li>
  <li>📊 <b>Auditorías diarias</b> y retroalimentación inmediata para que siempre estés mejorando — medimos calidad, atención al cliente y resultados de ventas.</li>
  <li>🌟 <b>Ambiente laboral saludable:</b> trabajo en equipo, reconocimiento público mensual, concursos internos, clima motivador.</li>
  <li>🕒 <b>Flexibilidad de turnos:</b> días de descanso “premio” para los mejores del mes y posibilidad de elegir horarios según performance.</li>
  <li>🎁 <b>Incentivos especiales:</b> premios, gift cards, viajes o salidas para los de mejor rendimiento; plan de carrera (ej: Asesor → Líder → Supervisor).</li>
  <li>🎯 <b>Estabilidad laboral:</b> inclusión en planilla desde el inicio, beneficios de salud, convenios y descuentos corporativos en productos o servicios aliados.</li>
</ul>

    </p>
    <div style="text-align:center;margin-top:18px">
      <button class="btn-neon-3d">
        💼 Quiero ser parte 💼
        <span class="aura"></span>
      </button>
    </div>
  </section>

  <!-- FOOTER -->
  <footer>© KontactoYa — Perú &amp; España </footer>

  <!-- LIBRERÍAS THREE.JS -->
  <script src="https://unpkg.com/three@0.154.0/build/three.min.js"></script>
  <script src="https://unpkg.com/three@0.154.0/examples/js/controls/OrbitControls.js"></script>

  <script>
  /* --------- FUNCIONES DE NAVEGACIÓN --------- */
  // Mostrar sección y ocultar hero
  function mostrar(id){
    document.getElementById('hero').style.display='none';
    document.querySelectorAll('.section').forEach(s=>{
      s.classList.remove('active'); s.setAttribute('aria-hidden','true');
    });
    const el = document.getElementById(id);
    el.classList.add('active'); el.setAttribute('aria-hidden','false');
    setTimeout(()=>window.scrollTo({top:el.offsetTop-80,behavior:'smooth'}),60);
  }
  // Mostrar hero y ocultar secciones
  function mostrarHero(){
    document.getElementById('hero').style.display='block';
    document.querySelectorAll('.section').forEach(s=>{
      s.classList.remove('active'); s.setAttribute('aria-hidden','true');
    });
    window.scrollTo({top:0,behavior:'smooth'});
  }

  /* --------- FONDO DE PARTÍCULAS CANVAS --------- */
  (function(){
    const c = document.getElementById('particles');
    const ctx = c.getContext('2d');
    let w= c.width = innerWidth, h = c.height = innerHeight;
    window.addEventListener('resize', ()=>{w=c.width=innerWidth;h=c.height=innerHeight;});
    const dots = Array.from({length:80}).map(()=>{ /* 80 partículas */
      return {
        x: Math.random()*w, y: Math.random()*h,
        r: Math.random()*2+0.8,
        dx:(Math.random()-0.5)*0.6, dy:(Math.random()-0.5)*0.6,
        hue: 250 + Math.random()*120
      };
    });
    function loop(){
      ctx.clearRect(0,0,w,h);
      dots.forEach(d=>{
        d.x+=d.dx; d.y+=d.dy;
        if(d.x<0||d.x>w)d.dx*=-1;
        if(d.y<0||d.y>h)d.dy*=-1;
        ctx.beginPath();
        ctx.globalAlpha=0.9;
        ctx.fillStyle = 'hsl('+(d.hue)+' 90% 60%)';
        ctx.shadowBlur = 12; ctx.shadowColor = ctx.fillStyle;
        ctx.arc(d.x,d.y,d.r,0,Math.PI*2); ctx.fill();
      });
      requestAnimationFrame(loop);
    }
    loop();
  })();

  /* --------- ESTELA DE PARTÍCULAS EN BOTONES --------- */
  document.querySelectorAll('.btn-neon-3d').forEach(btn=>{
    btn.addEventListener('mousemove',function(e){
      let rect = btn.getBoundingClientRect();
      let x = e.clientX - rect.left;
      let y = e.clientY - rect.top;
      let trail = document.createElement('span');
      trail.className = 'trail';
      trail.style.left = x + 'px';
      trail.style.top = y + 'px';
      trail.style.width = (28+Math.random()*26) + 'px';
      trail.style.height = trail.style.width;
      trail.style.background = 'radial-gradient(circle,rgba(255,0,200,0.19) 0%,rgba(0,200,255,0.09) 80%,rgba(0,0,0,0) 100%)';
      trail.style.boxShadow = '0 0 24px 6px #ff00cc88,0 0 48px 24px #00ccff33';
      btn.appendChild(trail);
      setTimeout(()=>btn.removeChild(trail),700);
    });
  });

  /* --------- FONDO LÍQUIDO THREE.JS CON SHADERS --------- */
  (function(){
    const container = document.getElementById('three-container');
    const scene = new THREE.Scene();
    const camera = new THREE.PerspectiveCamera(45, innerWidth/innerHeight, 0.1, 1000);
    camera.position.set(0, 1.2, 3.2);
    const renderer = new THREE.WebGLRenderer({antialias:true, alpha:true});
    renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2));
    renderer.setSize(innerWidth, innerHeight);
    renderer.outputColorSpace = THREE.SRGBColorSpace;
    container.appendChild(renderer.domElement);

    /* Controles de cámara */
    const controls = new THREE.OrbitControls(camera, renderer.domElement);
    controls.enablePan=false; controls.enableZoom=false;
    controls.autoRotate=true; controls.autoRotateSpeed=0.1; controls.enabled=false;

    /* Luces */
    const amb = new THREE.AmbientLight(0xffffff, 0.6); scene.add(amb);
    const dir = new THREE.DirectionalLight(0xffb7ff, 0.6); dir.position.set(5,5,5); scene.add(dir);

    /* Geometrías + Shaders personalizados */
    const geo = new THREE.PlaneGeometry(4.5, 2.6, 200, 120);
    const vertexShader = ` ... `;   // Vertex Shader con ruido simplex
    const fragmentShader = ` ... `; // Fragment Shader con degradado líquido

    const mat = new THREE.ShaderMaterial({
      vertexShader, fragmentShader, uniforms: {uTime:{value:0.0}},
      transparent: true, side: THREE.DoubleSide, blending: THREE.AdditiveBlending
    });

    const mesh = new THREE.Mesh(geo, mat);
    mesh.rotation.x = -0.35; mesh.position.set(0, 0.0, 0); scene.add(mesh);

    /* Segunda capa de líquido */
    const geo2 = new THREE.PlaneGeometry(3.6, 2.0, 160, 100);
    const mat2 = mat.clone(); mat2.uniforms = { uTime: { value: 0.0 } };
    const mesh2 = new THREE.Mesh(geo2, mat2);
    mesh2.position.set(-0.5, -0.25, -0.2); mesh2.rotation.x = -0.28; scene.add(mesh2);

    /* Animación */
    const clock = new THREE.Clock();
    function onResize(){
      renderer.setSize(innerWidth, innerHeight);
      camera.aspect = innerWidth/innerHeight; camera.updateProjectionMatrix();
    }
    window.addEventListener('resize', onResize);

    function animate(){
      const t = clock.getElapsedTime();
      mat.uniforms.uTime.value = t;
      mat2.uniforms.uTime.value = t*1.2 + 0.9;
      mesh.rotation.z = Math.sin(t*0.12)*0.08;
      mesh2.rotation.z = Math.cos(t*0.1)*0.06;
      renderer.render(scene, camera);
      requestAnimationFrame(animate);
    }
    animate();
  })();
  </script>
</body>
</html>
