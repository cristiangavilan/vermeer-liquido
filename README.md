# Vermeer Líquido: La Fragilidad del Píxel

![Mauritshuis Virtual](https://img.shields.io/badge/Museo-Mauritshuis_Virtual-d4af37?style=for-the-badge)
![p5.js](https://img.shields.io/badge/p5.js-v1.11.3-ed225d?style=for-the-badge&logo=p5.js)
![UNQ](https://img.shields.io/badge/Universidad-UNQ_Virtual-0055a5?style=for-the-badge)
![Licencia](https://img.shields.io/badge/Licencia-MIT-green?style=for-the-badge)

Obra de arte multimedial interactiva y generativa desarrollada en el entorno web mediante **p5.js**. La experiencia explora la fragilidad de la materia pictórica clásica frente al medio digital, transformando *La joven de la perla* (c. 1665) de Johannes Vermeer en un lienzo dinámico reactivo al comportamiento del espectador.

---

## 📜 Concepto Artístico

*Vermeer Líquido: La Fragilidad del Píxel* cuestiona la inmutabilidad de la pintura clásica en la era de la reproductibilidad digital. La simulación convierte el óleo en un pigmento fresco y fluido de memoria interactiva. 

A través de un ciclo de cuatro estados de conservación y destrucción, el usuario interactúa con la superficie física del lienzo: la punza, altera su tensión cromática, dispersa el pigmento mediante dinámicas de fluidos y posteriormente participa en su restauración interactiva.

---

## 🎨 Máquina de Estados e Interacción

La obra se rige por un sistema de **máquina de estados** que modula la física y el comportamiento visual del lienzo:

| Estado | Nombre | Descripción e Interacción |
| :--- | :--- | :--- |
| **Estado 0** | **Contemplación** | Exhibición estática y respetuosa de la obra intacta en su marco barroco de museo. |
| **Estado 1** | **Caos y Manchado** | **Clic Izquierdo / Toque Simple**: Punza el lienzo generando una deformación elástica (*ripple effect*) y una explosión de partículas de pigmento con física de gravedad, inercia y mezcla cromática (*smear*). |
| **Estado 2** | **Restauración Interactiva** | **Clic Derecho / Gesto de 2 Dedos**: Transforma el cursor o toque táctil en un campo de repulsión/escoba que barre las partículas y restaura la frescura de la pintura. |
| **Estado 3** | **Transición Suave** | **Clic Derecho / Gesto de 2 Dedos**: Inicia un fundido cruzado (*fade-in*) progresivo para reordenar la materia y retornar limpiamente al **Estado 0**. |

### 📱 Soporte Multitáctil y Móvil
La aplicación es plenamente responsive y soporta pantallas táctiles:
- **1 Dedo**: Punción y explosión de pigmento (equivalente a clic izquierdo).
- **2 Dedos**: Cambio de estado entre Caos, Restauración y Transición (equivalente a clic derecho).

---

## 🛠️ Tecnologías Empleadas

- **HTML5**: Estructura semántica simulando una sala de exhibición del museo *Mauritshuis*.
- **CSS3 Vanilla**: Sistema de diseño responsive con estética de galería barroca, iluminación *spotlight*, marcos tallados en oro 3D, placas de latón y efectos de *glassmorphism*.
- **JavaScript (ES6+)**: Control de eventos, máquina de estados y física vectorial de partículas.
- **p5.js (v1.11.3)**: Simulación de partículas, matemáticas de vectores 2D (`p5.Vector`) y manipulación directa de matrices de píxeles (`loadPixels()` / `updatePixels()`).
- **Processing (PDE)**: Código fuente original en Java/Processing como antecedente académico de la obra.

---

## 📁 Estructura del Repositorio

```bash
vermer_liquido_web/
├── index.html                  # Estructura principal y sala de exhibición virtual
├── favicon.svg                 # Icono institucional del proyecto
├── README.md                   # Documentación general del repositorio
├── css/
│   └── style.css               # Hoja de estilos (Diseño de Museo, Marco 3D y Responsive)
├── js/
│   ├── main.js                 # Lógica principal, bucle draw(), estados y deformación ondulatoria
│   └── particle.js             # Clase Particle (físicas vectoriales, masa y manchado cromático)
├── data/
│   └── vermeer.jpg             # Imagen de alta resolución de La joven de la perla
└── processing/ (antecedente)
    ├── gavilancristian_tpof_p3.pde  # Código antecedente en Processing Java
    └── particle.pde                 # Clase Particle antecedente en Processing Java
```

---

## 🚀 Ejecución Local

Para visualizar y probar la obra localmente:

1. **Clonar el repositorio**:
   ```bash
   git clone https://github.com/tu-usuario/vermeer-liquido-web.git
   cd vermeer-liquido-web
   ```

2. **Abrir en el navegador**:
   - Puedes abrir directamente el archivo `index.html` en cualquier navegador moderno (Chrome, Firefox, Edge, Safari).
   - O utilizar una extensión de servidor local como **Live Server** (VS Code) o un servidor HTTP simple:
     ```bash
     npx serve .
     ```

---

## 🎓 Contexto Académico y Créditos

Esta obra web es una adaptación del trabajo final de la materia **Programación Orientada al Arte Multimedial I (POAM 1)**.

- **Estudiante / Desarrollador**: Cristian Gavilan
- **Profesor de Cátedra**: Mauricio Guttierrez (2026)
- **Carrera**: Licenciatura en Artes y Tecnologías
- **Institución**: Universidad Nacional de Quilmes (UNQ Virtual)
- **Inspiración Pictórica**: *La joven de la perla* (c. 1665), Johannes Vermeer — Royal Picture Gallery Mauritshuis, La Haya.

---

## 📄 Licencia

Este proyecto está distribuido bajo la Licencia **MIT**. Consulta el archivo `LICENSE` para más detalles.
