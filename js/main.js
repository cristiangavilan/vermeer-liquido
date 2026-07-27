/* =============================================================================
   main.js
   Obra: Vermeer Líquido: La Fragilidad del Píxel
   Autor: Cristian Gavilan
   ============================================================================= */

// --- VARIABLES GLOBALES (TÉCNICA DE COPIA MAESTRA) ---
let originalPainting;
let freshPainting;

let particles = [];

// Máquina de estados principal:
// state = 0 -> Contemplación
// state = 1 -> Caos y Manchado
// state = 2 -> Escoba barredora de particulas
// state = 3 -> Transición Visual Suave
let state = 0;

let transitionAlpha = 0;
let transitionSpeed = 3.5;

let rippleX = 0;
let rippleY = 0;
let rippleTime = 0;
let rippleAmplitude = 0;

// =============================================================================
//  PRECARGA DE RECURSOS
// =============================================================================
function preload() {
  originalPainting = loadImage('data/vermeer.jpg');
}

// =============================================================================
//  CONFIGURACIÓN INICIAL
// =============================================================================
function setup() {
  let cnv = createCanvas(1080, 1264);
  cnv.parent('canvas-holder');

  // Desactivar el menú contextual al hacer clic derecho
  document.oncontextmenu = () => false;
  window.oncontextmenu = () => false;

  let holder = document.getElementById('canvas-holder');
  if (holder) {
    holder.addEventListener('contextmenu', (e) => e.preventDefault());
  }

  pixelDensity(1);

  originalPainting.resize(width, height);
  freshPainting = createImage(width, height);

  freshPainting.copy(
    originalPainting,
    0,
    0,
    width,
    height,
    0,
    0,
    width,
    height
  );

  originalPainting.loadPixels();
}

// =============================================================================
//  HELPER DE POSICIÓN DE ENTRADA (MOUSE O MÓVIL/TÁCTIL)
// =============================================================================
function getInputPos() {
  if (touches && touches.length > 0) {
    return { x: touches[0].x, y: touches[0].y };
  }
  return { x: mouseX, y: mouseY };
}

// =============================================================================
//  BUCLE PRINCIPAL DE RENDERIZADO
// =============================================================================
function draw() {
  switch (state) {
    case 0:
      image(originalPainting, 0, 0);
      break;
    case 1:
      caos();
      break;
    case 2:
      restauration();
      break;
    case 3:
      transition();
      break;
  }
}

// =============================================================================
//  LÓGICA DE ESTADO 1: CAOS Y MANCHADO
// =============================================================================
function caos() {
  drawBackground();

  let gravity = createVector(0, 0.18);

  freshPainting.loadPixels();

  for (let i = particles.length - 1; i >= 0; i--) {
    let p = particles[i];

    p.applyForce(gravity);
    p.update();
    p.stainCanvas(freshPainting);
    p.display();

    if (p.isDead()) {
      particles.splice(i, 1);
    }
  }

  freshPainting.updatePixels();
}

// =============================================================================
//  LÓGICA DE ESTADO 2: ESCOBA BARREDORA DE PARTÍCULAS (JUEGO INTERACTIVO)
// =============================================================================
function restauration() {
  drawBackground();

  let gravity = createVector(0, 0.18);

  freshPainting.loadPixels();

  // Obtener posición de interacción (mouse o toque táctil)
  let pos = getInputPos();
  let inputX = pos.x;
  let inputY = pos.y;

  // --- LÓGICA DE FÍSICA DE LAS PARTÍCULAS (ESCOBA BARREDORA / REPULSIÓN INTERACTIVA) ---
  // El cursor/dedo actúa exclusivamente como un campo de fuerza que barre y repele las gotas de pintura
  for (let i = particles.length - 1; i >= 0; i--) {
    let p = particles[i];

    p.applyForce(gravity);

    let inputPos = createVector(inputX, inputY);
    let dInput = p5.Vector.dist(inputPos, p.location);

    if (dInput < 75) {
      let repulsion = p5.Vector.sub(p.location, inputPos);
      repulsion.normalize();
      repulsion.mult(5.5); // Potente empuje de barrido
      p.applyForce(repulsion);
    }

    p.update();
    p.stainCanvas(freshPainting);
    p.display();

    if (p.isDead()) {
      particles.splice(i, 1);
    }
  }

  freshPainting.updatePixels();
}

// =============================================================================
//  LÓGICA DE ESTADO 3: TRANSICIÓN VISUAL SUAVE (FADE BACK TO STATE 0)
// =============================================================================
function transition() {
  drawBackground();

  tint(255, transitionAlpha);
  image(originalPainting, 0, 0);
  noTint();

  transitionAlpha += transitionSpeed;

  if (transitionAlpha >= 255) {
    state = 0;
    particles = [];
    freshPainting.copy(
      originalPainting,
      0,
      0,
      width,
      height,
      0,
      0,
      width,
      height
    );
    console.log('[transition()]: Retorno a Estado 0 completado.');
  }
}

// =============================================================================
//  DIBUJO DEL FONDO CON EFECTO DE OSCILACIÓN/ONDULACIÓN CAÓTICA DE LIENZO
// =============================================================================
function drawBackground() {
  if (rippleAmplitude > 0.1) {
    image(freshPainting, 0, 0);

    loadPixels();
    freshPainting.loadPixels();

    let r = 260;
    let rSq = r * r;
    let startX = max(0, Math.floor(rippleX - r));
    let endX = min(width, Math.floor(rippleX + r));
    let startY = max(0, Math.floor(rippleY - r));
    let endY = min(height, Math.floor(rippleY + r));

    rippleTime += 0.15;

    for (let y = startY; y < endY; y++) {
      for (let x = startX; x < endX; x++) {
        let dx = x - rippleX;
        let dy = y - rippleY;
        let dSq = dx * dx + dy * dy;

        if (dSq > 0 && dSq < rSq) {
          let distance = sqrt(dSq);
          let tension = pow(1.0 - distance / r, 2);
          
          let wave = sin(distance * 0.08 - rippleTime) * 15.0;
          let deform = (rippleAmplitude + wave) * tension;

          let sx = constrain(
            Math.floor(x + (dx / distance) * deform),
            0,
            width - 1
          );
          let sy = constrain(
            Math.floor(y + (dy / distance) * deform),
            0,
            height - 1
          );

          let dst = (x + y * width) * 4;
          let src = (sx + sy * freshPainting.width) * 4;

          pixels[dst]     = freshPainting.pixels[src];
          pixels[dst + 1] = freshPainting.pixels[src + 1];
          pixels[dst + 2] = freshPainting.pixels[src + 2];
          pixels[dst + 3] = freshPainting.pixels[src + 3];
        }
      }
    }

    updatePixels();

    let isPressing = mouseIsPressed || (touches && touches.length > 0);
    let isPrimaryAction = (mouseButton === LEFT) || (touches && touches.length === 1);

    if (isPressing && isPrimaryAction && state === 1) {
      rippleAmplitude = lerp(rippleAmplitude, 55.0, 0.35);
    } else {
      rippleAmplitude *= 0.85;
    }
  } else {
    image(freshPainting, 0, 0);
  }
}

// =============================================================================
//  INSTANCIACIÓN DE PARTÍCULAS Y ROTURA EN EL EPICENTRO DEL ESTALLIDO
// =============================================================================
function prepareParticles(targetX, targetY) {
  let posX = (targetX !== undefined) ? targetX : mouseX;
  let posY = (targetY !== undefined) ? targetY : mouseY;

  freshPainting.loadPixels();
  let splashRadius = 90;
  let startX = max(0, Math.floor(posX - splashRadius));
  let endX = min(width, Math.floor(posX + splashRadius));
  let startY = max(0, Math.floor(posY - splashRadius));
  let endY = min(height, Math.floor(posY + splashRadius));

  for (let x = startX; x < endX; x++) {
    for (let y = startY; y < endY; y++) {
      let dx = posX - x;
      let dy = posY - y;
      let d = sqrt(dx * dx + dy * dy);
      if (d < splashRadius) {
        let loc = (x + y * width) * 4;
        let factor = pow(1.0 - d / splashRadius, 1.2) * 0.9;
        freshPainting.pixels[loc]     = freshPainting.pixels[loc] * (1 - factor);
        freshPainting.pixels[loc + 1] = freshPainting.pixels[loc + 1] * (1 - factor);
        freshPainting.pixels[loc + 2] = freshPainting.pixels[loc + 2] * (1 - factor);
      }
    }
  }
  freshPainting.updatePixels();

  for (let i = 0; i < 500; i++) {
    particles.push(new Particle(createVector(posX, posY)));
  }
}

// =============================================================================
//  CONTROLADOR DE EVENTOS: MOUSE
// =============================================================================
function mousePressed() {
  if (state === 3) return;

  if (state === 0) {
    if (mouseButton === LEFT) {
      state = 1;
      rippleX = mouseX;
      rippleY = mouseY;
      rippleTime = 0;
      rippleAmplitude = 1.0;
      console.log('[mousePressed()]: Estado 1 --> Caos (Punción iniciada)');
    }
  } else if (state === 1) {
    if (mouseButton === LEFT) {
      rippleX = mouseX;
      rippleY = mouseY;
      rippleTime = 0;
      rippleAmplitude = 1.0;
      console.log('[mousePressed()]: Estado 1 --> Punción iniciada');
    } else if (mouseButton === RIGHT) {
      state = 2;
      console.log('[mousePressed()]: Estado 2 --> Restauración Interactiva');
    }
  } else if (state === 2) {
    if (mouseButton === RIGHT) {
      state = 3;
      transitionAlpha = 0.0;
      console.log('[mousePressed()]: Estado 3 --> Transición visual suave');
    }
  }
}

function mouseReleased() {
  if (state === 3) return;

  if (state === 1 && mouseButton === LEFT) {
    prepareParticles(mouseX, mouseY);
    console.log('[mouseReleased()]: Explosión de partículas');
  }
}

// =============================================================================
//  CONTROLADOR DE EVENTOS: TOUCH / MÓVIL
// =============================================================================
function touchStarted() {
  if (state === 3) return false;

  let pos = getInputPos();

  // Gestión multitáctil (2 dedos) en móviles para cambiar de estado
  if (touches && touches.length >= 2) {
    if (state === 1) {
      state = 2; // Caos -> Restauración
      console.log('[touchStarted()]: 2 dedos -> Estado 2: Restauración Interactiva');
    } else if (state === 2) {
      state = 3; // Restauración -> Transición Suave
      transitionAlpha = 0.0;
      console.log('[touchStarted()]: 2 dedos -> Estado 3: Transición Visual Suave');
    }
    return false;
  }

  // Toque simple (1 dedo)
  if (state === 0) {
    state = 1;
    rippleX = pos.x;
    rippleY = pos.y;
    rippleTime = 0;
    rippleAmplitude = 1.0;
    console.log('[touchStarted()]: Estado 1 --> Caos (Punción táctil iniciada)');
  } else if (state === 1) {
    rippleX = pos.x;
    rippleY = pos.y;
    rippleTime = 0;
    rippleAmplitude = 1.0;
  }

  return false; // Previene scroll predeterminado en celulares
}

function touchMoved() {
  if (state === 3) return false;
  // Previene gestos como pull-to-refresh o scroll mientras se arrastra el dedo
  return false;
}

function touchEnded() {
  if (state === 3) return false;

  if (state === 1) {
    let pos = getInputPos();
    prepareParticles(pos.x, pos.y);
    console.log('[touchEnded()]: Explosión táctil al soltar el dedo');
  }

  return false;
}
