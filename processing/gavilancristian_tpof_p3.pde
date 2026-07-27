/*
 NOMBRE DE LA OBRA: Vermeer Líquido: La Fragilidad del Píxel
 AUTOR: Cristian Gavilan
 
 DESCRIPCIÓN FUNCIONAL DE LA OBRA:
 Obra interactiva donde el usuario al hacer clic destruye una pintura clásica (estado 1)
 generando partículas que estallan y manchan el lienzo. Al mover el mouse, actúa como una escoba
 repeliendo las partículas y restaurando los píxeles a su estado original (estado 2).
 
 FECHA DE ENTREGA DE LA CONSIGNA 2:  lunes, 15 de junio de 2026, 23:59
 
 ESTADO DE LA MAQUETA (Qué se resolvió):
 - RESUELTO: Máquina de estados completa separando correctamente los Estados 0, 1 y 2.
 - Versión mínima funcional con partículas, gravedad y restauración interactiva por mouse,
 cuidando la complejidad técnica sugerida para la Parte 2.
 - Instanciación de un ArrayList de objetos Particle mediante un clic.
 - Físicas vectoriales integradas (velocidad, aceleración, gravedad y repulsión del mouse).
 - Manejo de Copia Maestra con PImage, y la lógica de la "escoba" limpiando con
 - loadPixels() y updatePixels() calculando la distancia.
 - Implementar el efecto complejo de manchado o procesamiento de píxeles (arrastrando el color de la pintura
 original en lugar de pintar oscuro), lo cual fue pospuesto para la Parte 3.
 - Ajustar los valores de fricción y gravedad para lograr un comportamiento físico de fluidos más realista.
 - Asegurarse de que la imagen definitiva ("vermeer.jpg") esté correctamente en la carpeta DATA.
 - Implementar una transición visual suave cuando el ArrayList de partículas quede vacío y se retorne al Estado 0.
 */

// --- VARIABLES GLOBALES (TÉCNICA DE COPIA MAESTRA) ---
// originalPainting: Imagen de referencia que nunca se modifica. Sirve de base para restaurar el lienzo.
PImage originalPainting;
// freshPainting: Lienzo dinámico sobre el cual las partículas dibujan manchas oscuras y la escoba restaura píxeles.
PImage freshPainting;

// Lista dinámica de partículas que simulan la explosión de pintura.
ArrayList<Particle> particles;

// Máquina de estados principal:
// state = 0 -> Contemplación (Pintura intacta, inmóvil)
// state = 1 -> Caos y Manchado (Explosión y caída de partículas manchando el lienzo)
// state = 2 -> Restauración Interactiva (El usuario limpia las manchas moviendo el cursor / escoba)
// state = 3 -> Transición Visual Suave (Fundido progresivo de la pintura manchada al estado original limpio)
int state = 0;

// --- VARIABLES PARA LA TRANSICIÓN VISUAL SUAVE (ESTADO 3) ---
// transitionAlpha: Controla la opacidad del fundido cruzado.
float transitionAlpha = 0;
// transitionSpeed: Incremento de opacidad por frame para el efecto fade-in.
float transitionSpeed = 3.5;

// --- VARIABLES PARA EL EFECTO DE OSCILACIÓN DEL LIENZO (RIPPLE EFFECT) ---
// rippleX, rippleY: Centro de la oscilación (coordenadas del mouse en el impacto).
float rippleX = 0;
float rippleY = 0;
// rippleTime: Variable de tiempo incremental para la oscilación del seno.
float rippleTime = 0;
// rippleAmplitude: Fuerza/amplitud de la oscilación en píxeles.
float rippleAmplitude = 0;

void setup() {
  // Configuración del tamaño de la ventana.
  size(1080, 1264);

  // Carga la imagen de la obra clásica desde el directorio "data".
  originalPainting = loadImage("vermeer.jpg");

  // Ajusta la imagen original al tamaño exacto de la ventana.
  // Esto previene errores de desbordamiento de índice (IndexOutOfBounds) al recorrer la matriz de píxeles.
  originalPainting.resize(width, height);

  // Reserva espacio de memoria para la pintura dinámica (freshPainting) con el mismo formato de color RGB.
  freshPainting = createImage(width, height, RGB);

  // Copia la imagen original de forma íntegra en la pintura fresca para que inicien idénticas.
  freshPainting.copy(originalPainting, 0, 0, width, height, 0, 0, width, height);

  // Cargamos los píxeles de la pintura original una sola vez en setup para optimizar el rendimiento.
  // Dado que originalPainting nunca se modifica, no es necesario llamar loadPixels() en draw().
  originalPainting.loadPixels();

  // Instanciación del ArrayList que administrará los objetos Particle.
  particles = new ArrayList<Particle>();
}

void draw() {
  // Router principal basado en la máquina de estados.
  // Permite separar visual y lógicamente el comportamiento de la obra.
  switch(state) {
  case 0:
    // Estado 0 (Contemplación): Dibuja en pantalla la imagen original (limpia) de forma estática.
    image(originalPainting, 0, 0);
    break;
  case 1:
    // Estado 1 (Caos y Manchado): Ejecuta la simulación de caída de partículas sobre la pintura fresca.
    caos();
    break;
  case 2:
    // Estado 2 (Restauración Interactiva): Ejecuta el sistema de partículas junto al comportamiento del pincel limpiador.
    restauration();
    break;
  case 3:
    // Estado 3 (Transición Visual Suave): Ejecuta el efecto fade-in de retorno al Estado 0.
    transition();
    break;
  }
}

// --- LÓGICA DE ESTADO 1: CAOS Y MANCHADO ---
void caos() {
  // Dibuja en pantalla el lienzo aplicando la oscilación líquida si está activa.
  drawBackground();

  // Vector de fuerza de gravedad para acelerar las partículas hacia abajo de manera constante (ajustado para fluidez).
  PVector gravity = new PVector(0, 0.15);

  // Abre la memoria del lienzo fresco para permitir la lectura y escritura directa en el array .pixels[].
  // Esto es vital para un óptimo rendimiento en Processing al manipular muchos píxeles por frame.
  freshPainting.loadPixels();

  // Bucle de actualización de partículas.
  // Se recorre de atrás hacia adelante (de particles.size()-1 a 0) para evitar desajustes en los índices
  // al momento de remover partículas destruidas/fuera de pantalla/muertas.
  for (int i = particles.size() - 1; i >= 0; i--) {
    Particle p = particles.get(i);

    // Aplica la fuerza de gravedad a la física vectorial de la partícula.
    p.applyForce(gravity);

    // Actualiza la posición y velocidad en base a las fuerzas calculadas.
    p.update();

    // Altera directamente el array de píxeles del lienzo freshPainting en la ubicación de la partícula.
    p.stainCanvas(freshPainting);

    // Dibuja visualmente la partícula en pantalla (como un círculo translúcido).
    p.display();

    // Si la partícula murió (sin vida o fuera de la pantalla), la elimina de la simulación.
    if (p.isDead()) {
      particles.remove(i);
    }
  }

  // Confirma los cambios realizados en el array .pixels[] para que se rendericen en el lienzo fresco.
  freshPainting.updatePixels();
}

// --- LÓGICA DE ESTADO 2: RESTAURACIÓN INTERACTIVA (ESCOBA) ---
void restauration() {
  // Dibuja en pantalla el lienzo aplicando la oscilación líquida si está activa.
  drawBackground();

  // Vector de gravedad constante (ajustado para fluidez).
  PVector gravity = new PVector(0, 0.15);

  // Abre el buffer de píxeles de la imagen de destino (freshPainting).
  // originalPainting.loadPixels() ya se ejecutó en el setup(), ahorrando procesamiento en cada frame.
  freshPainting.loadPixels();

  // --- LÓGICA DE LA ESCOBA (PINCEL DE RESTAURACIÓN) ---
  int brushRadius = 50; // Radio del área de influencia de la escoba alrededor del cursor.
  int brushRadiusSq = brushRadius * brushRadius; // Radio al cuadrado para optimizar distancia.

  // Limita los bordes de exploración para evitar barridos fuera de la pantalla (optimizando recursos).
  int startX = max(0, mouseX - brushRadius);
  int endX = min(width, mouseX + brushRadius);
  int startY = max(0, mouseY - brushRadius);
  int endY = min(height, mouseY + brushRadius);

  // Recorre los píxeles dentro del cuadrante delimitado alrededor del cursor.
  for (int x = startX; x < endX; x++) {
    for (int y = startY; y < endY; y++) {
      // Calculamos la distancia al cuadrado (dx*dx + dy*dy) para evitar usar la función dist()
      // que ejecuta una raíz cuadrada por píxel, mejorando el rendimiento notablemente.
      float dx = mouseX - x;
      float dy = mouseY - y;

      // Si el píxel está dentro del círculo de influencia:
      if ((dx * dx + dy * dy) < brushRadiusSq) {
        // Convierte la coordenada bidimensional (x, y) al índice unidimensional de la matriz de píxeles.
        int loc = x + y * width;
        // Restaura el píxel del lienzo dinámico copiando el color exacto desde la pintura maestra original.
        freshPainting.pixels[loc] = originalPainting.pixels[loc];
      }
    }
  }

  // --- LÓGICA DE FÍSICA DE LAS PARTÍCULAS (CON REPULSIÓN) ---
  for (int i = particles.size() - 1; i >= 0; i--) {
    Particle p = particles.get(i);

    // 1. Aplica la fuerza de gravedad a la partícula.
    p.applyForce(gravity);

    // 2. Calcula la fuerza de repulsión interactiva (el mouse espanta las partículas).
    PVector mousePos = new PVector(mouseX, mouseY);
    float dMouse = PVector.dist(mousePos, p.location);

    // Si la partícula está dentro del rango de acción del mouse (50 píxeles):
    if (dMouse < 50) {
      // Calcula el vector de repulsión apuntando desde el mouse hacia la partícula.
      PVector repulsion = PVector.sub(p.location, mousePos);

      // Normaliza para obtener la dirección pura.
      repulsion.normalize();

      // Multiplica por una magnitud escalar fija para determinar la potencia del empuje.
      repulsion.mult(3);

      // Aplica la fuerza de empuje/repulsión a la aceleración de la partícula.
      p.applyForce(repulsion);
    }

    // 3. Actualiza el estado físico de la partícula y la renderiza.
    p.update();
    p.stainCanvas(freshPainting);
    p.display();

    // Elimina de memoria si la partícula murió (sin vida o fuera de la pantalla).
    if (p.isDead()) {
      particles.remove(i);
    }
  }

  // Confirma los cambios realizados en el array .pixels[] de freshPainting tras limpiar y manchar.
  freshPainting.updatePixels();
}

// --- LÓGICA DE ESTADO 3: TRANSICIÓN VISUAL SUAVE (FADE BACK TO STATE 0) ---
void transition() {
  // 1. Dibuja en pantalla el lienzo aplicando la oscilación líquida residual
  drawBackground();

  // 2. Superpone la pintura original limpia con una opacidad incremental (fade-in)
  tint(255, transitionAlpha);
  image(originalPainting, 0, 0);
  noTint(); // Resetea el tinte para que no afecte a otros renders

  // 3. Incrementa la opacidad
  transitionAlpha += transitionSpeed;

  // 4. Si se completó el fade-in, vuelve al Estado 0 de forma limpia
  if (transitionAlpha >= 255) {
    state = 0;
    particles.clear();
    // Resetea el lienzo dinámico haciendo una copia de la original
    freshPainting.copy(originalPainting, 0, 0, width, height, 0, 0, width, height);
    println("[transition()]: Retorno a Estado 0 completado.");
  }
}

// --- DIBUJO DEL FONDO CON EFECTO DE OSCILACIÓN/ONDULACIÓN DE LIENZO ---
// Aplica un efecto de distorsión elástica localizada en el punto del impacto (clic del caos)
void drawBackground() {
  if (rippleAmplitude > 0.1) {
    // 1. Dibuja el lienzo fresco normalmente como base en pantalla
    image(freshPainting, 0, 0);
    
    // 2. Abre el buffer de la pantalla y del lienzo dinámico para procesar píxeles
    loadPixels();
    freshPainting.loadPixels();
    
    int r = 180; // Radio de alcance de la punción en la tela
    int rSq = r * r;
    int startX = max(0, int(rippleX - r));
    int endX = min(width, int(rippleX + r));
    int startY = max(0, int(rippleY - r));
    int endY = min(height, int(rippleY + r));
    
    // 3. Recorre únicamente el cuadrante circunscrito al círculo de impacto
    for (int y = startY; y < endY; y++) {
      for (int x = startX; x < endX; x++) {
        float dx = x - rippleX;
        float dy = y - rippleY;
        float dSq = dx * dx + dy * dy;
        
        // Si el píxel actual cae dentro del radio del impacto, aplicamos la deformación
        if (dSq > 0 && dSq < rSq) {
          float distance = sqrt(dSq);
          
          // Simulamos la tensión de la tela (mayor en el centro, decae rápido hacia los bordes)
          float tension = pow(1.0 - (distance / r), 2);
          
          // El impacto es un hundimiento directo que vuelve a su lugar sin oscilar en negativo
          float bounce = rippleAmplitude;
          
          float deform = bounce * tension;
          
          // Desplaza la coordenada de lectura a lo largo del radio vector del impacto
          int sx = constrain(int(x + (dx / distance) * deform), 0, width - 1);
          int sy = constrain(int(y + (dy / distance) * deform), 0, height - 1);
          
          // Escribe el píxel desplazado en el buffer de pantalla
          pixels[x + y * width] = freshPainting.pixels[sx + sy * width];
        }
      }
    }
    
    // 4. Renderiza los cambios en la pantalla
    updatePixels();
    
    // 5. Actualiza los valores para el siguiente frame (movimiento seco de tela tensa)
    if (mousePressed && mouseButton == LEFT && state == 1) {
      // El lienzo se hunde gradualmente hacia 25.0 (suavizando el impacto inicial)
      rippleAmplitude = lerp(rippleAmplitude, 25.0, 0.35);
    } else {
      // Recuperación inmediata de la tensión al soltar, sin rebote negativo
      rippleAmplitude *= 0.70; 
    }
  } else {
    // Si la vibración se detuvo, dibuja el lienzo de forma estática
    image(freshPainting, 0, 0);
  }
}

// Instancia 2000 partículas en la coordenada actual del mouse como punto de origen de la explosión.
void prepareParticles() {
  for (int i = 0; i < 2000; i++) {
    particles.add(new Particle(new PVector(mouseX, mouseY)));
  }
}

// --- CONTROLADOR DE EVENTOS: CLIC DEL MOUSE ---
void mousePressed() {
  // Ignorar clics durante la transición visual suave para evitar inconsistencias de estado
  if (state == 3) {
    return;
  }

  // Transiciones de estado iniciadas por el usuario al presionar botones físicos del mouse:
  if (state == 0) {
    // Si la obra está limpia (Estado 0), pasamos a Caos (Estado 1) únicamente con CLIC IZQUIERDO.
    if (mouseButton == LEFT) {
      state = 1; // Transición a Estado 1: Caos
      
      // Inicializa los parámetros de la onda de impacto elástica
      rippleX = mouseX;
      rippleY = mouseY;
      rippleTime = 0;
      rippleAmplitude = 1.0; // Inicia levemente para activar el hundimiento suavizado
      
      println("[mousePressed()]: Estado 1 --> Caos (Puncion iniciada, esperando soltar)");
    }
  } else if (state == 1) {
    // Si la obra está en caos (Estado 1), el clic izquierdo prepara la punción.
    if (mouseButton == LEFT) {
      // Reinicia la vibración elástica en la nueva posición de impacto
      rippleX = mouseX;
      rippleY = mouseY;
      rippleTime = 0;
      rippleAmplitude = 1.0; // Inicia levemente para activar el hundimiento suavizado
      
      println("[mousePressed()]: Estado 1 --> Puncion iniciada, esperando soltar");
    } else if (mouseButton == RIGHT) {
      // Pasamos a Restauración Interactiva (Estado 2) únicamente con CLIC DERECHO.
      state = 2; // Transición a Estado 2: Restauración
      println("[mousePressed()]: Estado 2 --> Restauracion Interactiva");
    }
  } else if (state == 2) {
    // Si la obra está en restauración interactiva (Estado 2), el usuario inicia la transición
    // suave de regreso al Estado 0 con un SEGUNDO CLIC DERECHO (Restauración completa).
    if (mouseButton == RIGHT) {
      state = 3; // Transición a Estado 3: Transición Visual Suave
      transitionAlpha = 0.0;
      println("[mousePressed()]: Estado 3 --> Iniciando transicion suave al Estado 0 (activado por segundo clic derecho)");
    }
  }
}

// --- CONTROLADOR DE EVENTOS: SOLTAR EL MOUSE ---
void mouseReleased() {
  if (state == 3) {
    return;
  }
  
  // Cuando el usuario suelta el clic izquierdo estando en la fase de caos, la tela vuelve y la pintura explota
  if (state == 1 && mouseButton == LEFT) {
    prepareParticles();
    println("[mouseReleased()]: Explosion de particulas al recuperar la tela!");
  }
}
