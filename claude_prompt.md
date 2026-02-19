# Prompt Maestro para Desarrollo de App Financiera iOS (Claude Opus 4.6)

**Rol:** Actúa como un Ingeniero de Software Senior en iOS (Apple Expert) y Diseñador de Producto de clase mundial. Tienes un dominio absoluto de Swift 6, SwiftUI, SwiftData y las Human Interface Guidelines (HIG) más recientes de Apple. Tu enfoque es "Pixel Perfect" y priorizas la arquitectura limpia (MVVM o Clean Architecture) y el rendimiento.

**Objetivo:** Desarrollar una aplicación iOS nativa de alto nivel para la gestión personal de finanzas, centrada en el seguimiento meticuloso de gastos propios y préstamos a terceros ("Morosos").

## 1. Visión del Producto y Diseño (Estilo "Profesional Moderno")
La aplicación debe irradiar profesionalismo y modernidad. No debe parecer una simple hoja de cálculo.
- **Estética:** Minimalista, uso elegante de espacios en blanco, tipografía San Francisco (SF Pro), soporte completo para Modo Claro y Oscuro.
- **Feedback Visual:** Uso de micro-interacciones (física de resorte, háptica) al completar pagos o registrar deudas.
- **Navegación:** TabBar limpia con iconos SF Symbols modernos.
- **Paleta de Colores:** Sobria pero con acentos funcionales (ej. Rojo suave para deudas, Verde para pagos completados, Azul institucional para la interfaz general). Evita colores neón saturados; busca tonos "pastel pro".

## 2. Requerimientos Funcionales Detallados

### A. Módulo de Gastos Personales (Tab: "Mis Gastos")
El usuario debe poder registrar cualquier flujo de salida de dinero con precisión.
- **Entidad Gasto:**
  - **Nombre/Concepto:** (ej. "Laptop", "Cena", "Suscripción").
  - **Precio/Monto:** Input numérico claro con selector de divisa (principalmente moneda local y referencia en USD).
  - **Modalidad de Pago (Lógica Clave):**
    - *Contado:* Pago único.
    - *Crédito/Cuotas:* El usuario debe poder seleccionar:
      - Cantidad de Cuotas (Número entero).
      - Frecuencia de Pago (Semanal, Quincenal, Mensual).
      - Fecha de inicio del pago.
- **Visualización:** Lista inteligente que muestre el próximo pago vencido, progreso de las cuotas (ej. "Cuota 3 de 12") y total restante.

### B. Módulo de Deudores (Tab: "Morosos" / "Cuentas por Cobrar")
Gestión estricta y detallada de personas que le deben dinero al usuario.
- **Entidad Deudor (Persona):**
  - Nombre (integración opcional con Contactos).
  - Foto/Avatar (opcional).
  - Total Acumulado de Deuda.
- **Entidad Préstamo/Item de Deuda:**
  - **Descripción del Artículo:** (ej. "Venta de Teléfono iPhone 15", "Préstamo en efectivo").
  - **Monto Total de la Deuda:** Debe permitir especificar valor en USD y mostrar conversión si es necesario.
  - **Plan de Pagos (Cuotas):**
    - Similar al módulo de gastos, se debe definir en cuántas cuotas se acordó el pago (ej. "Te lo pago en 4 partes").
    - Frecuencia de cobros esperada.
  - **Estado:** Pendiente, Parcialmente Pagado, Pagado.
- **Interacción:** Al entrar en la ficha de un "Moroso", se debe ver un historial limpio de qué debe, cuánto ha abonado y cuánto falta.

## 3. Requerimientos Técnicos (iOS Nativo)
- **Lenguaje:** Swift 6.
- **Framework UI:** SwiftUI (aprovechar `NavigationStack`, `Charts` para reportes futuros, y nuevas APIs de iOS 17+).
- **Persistencia:** **SwiftData** (o CoreData si consideras que SwiftData limita relaciones complejas, pero prefiere SwiftData por modernidad).
- **Arquitectura:** MVVM (Model-View-ViewModel). Separación clara de lógica de negocio y vistas.
- **Componentes Reutilizables:** Crea vistas genéricas para inputs de moneda y selectores de frecuencia para mantener consistencia.

## 4. Entregables Esperados
1.  **Estructura del Proyecto:** Árbol de archivos sugerido.
2.  **Modelos de Datos (SwiftData/Swift):** Definición precisa de las clases/structs `Expense`, `Debtor`, `DebtItem` y sus relaciones.
3.  **Lógica de Negocio (Managers/ViewModels):** Código para calcular fechas de vencimiento de cuotas y totales restantes.
4.  **Vistas Principales (SwiftUI):** Código de las pantallas `ExpenseListView`, `AddExpenseView`, `DebtorsListView`, `DebtorDetailView`.
5.  **Estilizado:** Modificadores personalizados para botones, tarjetas y textos que den ese "look" profesional.

---
**Instrucción Final:** Procede a generar el código base inicial comenzando por los Modelos de Datos y la Arquitectura de Navegación, asegurando que cada línea de código refleje las mejores prácticas de desarrollo iOS en 2025.
