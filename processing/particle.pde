class Particle {
  // --- PROPIEDADES FÍSICAS DE LA PARTÍCULA ---
  // location: Vector de posición actual (x, y) de la partícula.
  PVector location;
  // velocity: Vector de velocidad actual (variación de la posición en cada frame).
  PVector velocity;
  // acceleration: Vector de aceleración (variación de la velocidad por acumulación de fuerzas).
  PVector acceleration;
  // mass: Masa de la partícula, utilizada para calcular la inercia (a mayor masa, menos aceleración ante una misma fuerza).
  float mass;

  // --- PROPIEDADES VISUALES Y DE CICLO DE VIDA ---
  // c: Color actual de la pintura que la partícula arrastra y mezcla.
  color c;
  // lifespan: Nivel de vida de la partícula (de 255 a 0), controla su desaparición y opacidad.
  float lifespan;

  // --- CONSTRUCTOR DE LA CLASE ---
  // l: Vector con la posición inicial donde estalla la partícula (coordenadas del mouse).
  Particle(PVector l) {
    // Realizamos una copia del vector de posición original para evitar alterar la referencia original.
    location = l.copy();
    // Inicializamos la aceleración en 0.
    acceleration = new PVector(0, 0);
    // Configura un vector 2D en una dirección aleatoria de 360 grados para la explosión inicial.
    velocity = PVector.random2D();
    // Multiplica el vector unitario por un escalar aleatorio para dar velocidades de explosión desiguales.
    velocity.mult(random(2, 8));
    // Asigna una masa aleatoria entre 1 y 3.
    mass = random(1, 3);
    // Inicializa el tiempo de vida con un valor aleatorio para agregar asimetría orgánica.
    lifespan = random(200, 255);

    // Muestrea el color inicial de originalPainting cerca del punto de origen de la explosión.
    int sampleX = constrain(int(location.x + random(-15, 15)), 0, originalPainting.width - 1);
    int sampleY = constrain(int(location.y + random(-15, 15)), 0, originalPainting.height - 1);
    c = originalPainting.pixels[sampleX + sampleY * originalPainting.width];
  }

  // --- APLICACIÓN DE FUERZAS ---
  // Utiliza la Segunda Ley de Newton resumida: F = M * A, despejada como A = F / M.
  // De esta manera, fuerzas aplicadas a partículas más pesadas causarán cambios de movimiento más lentos.
  void applyForce(PVector force) {
    // Divide la fuerza recibida por la masa de la partícula.
    PVector f = PVector.div(force, mass);
    // Agrega la fuerza resultante a la aceleración acumulada del frame actual.
    acceleration.add(f);
  }

  // --- ACTUALIZACIÓN DE FÍSICAS VECTORIALES Y ESTADO ---
  void update() {
    // 1. Modifica la velocidad agregando la aceleración acumulada del frame.
    velocity.add(acceleration);
    // 2. Aplica fricción (factor de amortiguación) para simular la viscosidad del medio fluido.
    velocity.mult(0.96);
    // 3. Limita la velocidad máxima para evitar que las partículas viajen demasiado rápido.
    velocity.limit(8);
    // 4. Modifica la posición sumándole la velocidad del frame actual.
    location.add(velocity);
    // 5. Resetea la aceleración a 0 para que no se acumule.
    acceleration.mult(0);

    // 6. Reduce el tiempo de vida de la partícula.
    lifespan -= random(1.5, 3.0);

    // 7. Efecto de evolución cromática de la gota (Transformación Cromática).
    // La partícula "recoge" la pintura subyacente a medida que viaja, evolucionando su color de base 'c'.
    int px = constrain(int(location.x), 0, originalPainting.width - 1);
    int py = constrain(int(location.y), 0, originalPainting.height - 1);
    color originalColor = originalPainting.pixels[px + py * originalPainting.width];

    // Mezcla una mínima porción del color subyacente para mantener la viveza y que no se vuelva oscuro.
    c = lerpColor(c, originalColor, 0.05);
  }

  // --- MANCHADO DEL LIENZO DINÁMICO (TRANSFORMACIÓN CROMÁTICA / SMEAR) ---
  // Arrastra el color de los píxeles adyacentes para crear un efecto de pintura fresca,
  // logrando una integración más orgánica en lugar de generar una mancha oscura.
  void stainCanvas(PImage canvas) {
    int x = int(location.x);
    int y = int(location.y);
    int w = canvas.width;
    int h = canvas.height;

    // Evita desbordamientos y caídas del programa. Margen de 1 píxel para los vecinos.
    if (x >= 1 && x < w - 1 && y >= 1 && y < h - 1) {
      int loc = x + y * w;

      // Tomamos el color de donde venía la partícula para simular el arrastre de líquido (smear)
      int backX = constrain(int(location.x - velocity.x * 1.5), 0, w - 1);
      int backY = constrain(int(location.y - velocity.y * 1.5), 0, h - 1);
      color draggedColor = canvas.pixels[backX + backY * w];

      // Mezclamos el color arrastrado con la identidad cromática propia de la gota ('c')
      color mixedColor = lerpColor(draggedColor, c, 0.15);

      // La intensidad del manchado disminuye suavemente a medida que la partícula pierde vida.
      float strength = map(lifespan, 0, 255, 0.05, 0.35);

      // Aplicamos la transformación cromática en el pixel central y sus vecinos inmediatos (patrón de cruz)
      canvas.pixels[loc] = lerpColor(canvas.pixels[loc], mixedColor, strength);
      canvas.pixels[loc - 1] = lerpColor(canvas.pixels[loc - 1], mixedColor, strength * 0.6);
      canvas.pixels[loc + 1] = lerpColor(canvas.pixels[loc + 1], mixedColor, strength * 0.6);
      canvas.pixels[loc - w] = lerpColor(canvas.pixels[loc - w], mixedColor, strength * 0.6);
      canvas.pixels[loc + w] = lerpColor(canvas.pixels[loc + w], mixedColor, strength * 0.6);
    }
  }

  // --- RENDERIZADO VISUAL ---
  void display() {
    noStroke(); // Sin bordes exteriores.
    // Dibuja la partícula con el color que va arrastrando, aplicando opacidad proporcional a su lifespan.
    fill(c, map(lifespan, 0, 255, 0, 180));
    // El diámetro se basa en la masa multiplicada por 4 para darle un tamaño visible coherente con su peso.
    ellipse(location.x, location.y, mass * 4, mass * 4);
  }

  // --- DETECTOR DE MUERTE O LÍMITES ---
  // Devuelve verdadero si la partícula se quedó sin vida o si salió de los límites físicos de la pantalla.
  boolean isDead() {
    boolean offScreen = (location.x < 0 || location.x > width || location.y < 0 || location.y > height);
    return (lifespan <= 0 || offScreen);
  }
}
