/* =============================================================================
   particle.js
   Obra: Vermeer Líquido: La Fragilidad del Píxel
   Autor: Cristian Gavilan
   ============================================================================= */

class Particle {
  // --- CONSTRUCTOR ---
  // l: p5.Vector con la posición inicial de la explosión (coordenadas del cursor).
  constructor(l) {
    // Copia del vector de posición original.
    this.location = l.copy();
    // Aceleración inicial en (0, 0).
    this.acceleration = createVector(0, 0);

    // Vector de explosión inicial potente y dinámico (6 a 20 px/frame)
    this.velocity = p5.Vector.random2D();
    this.velocity.mult(random(6, 20));

    // Masa aleatoria entre 1.5 y 4.0 para mayor presencia visual
    this.mass = random(1.5, 4.0);

    // Tiempo de vida extendido (260 a 380 frames) para trayectorias de largo alcance
    this.lifespan = random(260, 380);
    this.maxLifespan = this.lifespan;

    // Muestrea el color inicial de originalPainting en el epicentro de la explosión
    let sampleX = constrain(
      Math.floor(this.location.x + random(-25, 25)),
      0,
      originalPainting.width - 1
    );
    let sampleY = constrain(
      Math.floor(this.location.y + random(-25, 25)),
      0,
      originalPainting.height - 1
    );

    // Índice directo RGBA de 4 bytes: loc = (x + y * width) * 4
    let idx = (sampleX + sampleY * originalPainting.width) * 4;
    this.r = originalPainting.pixels[idx];
    this.g = originalPainting.pixels[idx + 1];
    this.b = originalPainting.pixels[idx + 2];
  }

  // --- APLICACIÓN DE FUERZAS (F = M·A  =>  A = F / M) ---
  applyForce(force) {
    let f = p5.Vector.div(force, this.mass);
    this.acceleration.add(f);
  }

  // --- ACTUALIZACIÓN DE FÍSICAS VECTORIALES Y ESTADO ---
  update() {
    // 1. Modifica la velocidad agregando la aceleración acumulada.
    this.velocity.add(this.acceleration);
    // 2. Fricción retenida (0.975) para preservar la inercia a larga distancia.
    this.velocity.mult(0.975);
    // 3. Velocidad máxima elevada (18 px/frame).
    this.velocity.limit(18);
    // 4. Modifica la posición sumándole la velocidad.
    this.location.add(this.velocity);
    // 5. Resetea la aceleración.
    this.acceleration.mult(0);

    // 6. Decaimiento de vida progresivo y controlado (0.8 a 1.8 por frame).
    this.lifespan -= random(0.8, 1.8);

    // 7. Transformación cromática: la partícula recoge la pintura subyacente.
    let px = constrain(
      Math.floor(this.location.x),
      0,
      originalPainting.width - 1
    );
    let py = constrain(
      Math.floor(this.location.y),
      0,
      originalPainting.height - 1
    );
    let oidx = (px + py * originalPainting.width) * 4;

    let origR = originalPainting.pixels[oidx];
    let origG = originalPainting.pixels[oidx + 1];
    let origB = originalPainting.pixels[oidx + 2];

    // Mezcla cromática suave entre los colores de la pintura.
    this.r += (origR - this.r) * 0.05;
    this.g += (origG - this.g) * 0.05;
    this.b += (origB - this.b) * 0.05;
  }

  // --- MANCHADO DEL LIENZO DINÁMICO (TRANSFORMACIÓN CROMÁTICA / SMEAR DENSE) ---
  stainCanvas(canvas) {
    let x = Math.floor(this.location.x);
    let y = Math.floor(this.location.y);
    let w = canvas.width;
    let h = canvas.height;

    if (x >= 2 && x < w - 2 && y >= 2 && y < h - 2) {
      let loc = (x + y * w) * 4;

      // Color arrastrado desde la trayectoria previa (efecto smear denso)
      let backX = constrain(
        Math.floor(this.location.x - this.velocity.x * 2.0),
        0,
        w - 1
      );
      let backY = constrain(
        Math.floor(this.location.y - this.velocity.y * 2.0),
        0,
        h - 1
      );
      let backIdx = (backX + backY * w) * 4;

      let draggedR = canvas.pixels[backIdx];
      let draggedG = canvas.pixels[backIdx + 1];
      let draggedB = canvas.pixels[backIdx + 2];

      let mixedR = draggedR + (this.r - draggedR) * 0.25;
      let mixedG = draggedG + (this.g - draggedG) * 0.25;
      let mixedB = draggedB + (this.b - draggedB) * 0.25;

      // Intensidad de cobertura opaca para ocultar el fondo original
      let strength = map(this.lifespan, 0, this.maxLifespan, 0.15, 0.65);
      let s06 = strength * 0.7;

      // Núcleo central
      canvas.pixels[loc]     += (mixedR - canvas.pixels[loc]) * strength;
      canvas.pixels[loc + 1] += (mixedG - canvas.pixels[loc + 1]) * strength;
      canvas.pixels[loc + 2] += (mixedB - canvas.pixels[loc + 2]) * strength;
      canvas.pixels[loc + 3]  = 255;

      // Vecinos inmediatos (patrón cruz ampliado)
      let offsets = [-4, 4, -w * 4, w * 4, -8, 8, -w * 8, w * 8];
      for (let i = 0; i < offsets.length; i++) {
        let nLoc = loc + offsets[i];
        canvas.pixels[nLoc]     += (mixedR - canvas.pixels[nLoc]) * s06;
        canvas.pixels[nLoc + 1] += (mixedG - canvas.pixels[nLoc + 1]) * s06;
        canvas.pixels[nLoc + 2] += (mixedB - canvas.pixels[nLoc + 2]) * s06;
        canvas.pixels[nLoc + 3]  = 255;
      }
    }
  }

  // --- RENDERIZADO VISUAL ---
  display() {
    noStroke();
    let alphaVal = map(this.lifespan, 0, this.maxLifespan, 0, 220);
    fill(this.r, this.g, this.b, alphaVal);
    ellipse(this.location.x, this.location.y, this.mass * 5, this.mass * 5);
  }

  // --- DETECTOR DE MUERTE O LÍMITES ---
  isDead() {
    let offScreen =
      this.location.x < -50 ||
      this.location.x > width + 50 ||
      this.location.y < -50 ||
      this.location.y > height + 50;
    return this.lifespan <= 0 || offScreen;
  }
}
