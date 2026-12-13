# Smart Hike Quito - Monitor de Seguridad y Telemetría en Ruta

Aplicación móvil nativa desarrollada con Flutter y Dart para evaluar la seguridad en senderos y rutas de montaña mediante la integración de sensores físicos del dispositivo (GPS, acelerómetro y magnetómetro) y datos meteorológicos en tiempo real.

**Repositorio:** https://github.com/MaCaReNo26/Aplicaci-n-Flutter-  
**Autor:** Alex Suárez  
**Asignatura:** Desarrollo de Aplicaciones Móviles - Escuela Politécnica Nacional (EPN)  
**Modalidad:** Individual

---

## 1. Análisis de la Problemática y Propuesta de Valor

### Problema y Usuarios

En zonas de montaña y senderismo en Quito y sus alrededores (como el Parque Metropolitano, el Chaquiñán o el Rucu Pichincha), las condiciones climáticas cambian drásticamente según la altitud. Los excursionistas y caminantes urbanos suelen revisar únicamente el pronóstico general de la ciudad, el cual no refleja ráfagas de viento en altura, precipitaciones localizadas ni el riesgo térmico asociado a la elevación.

### Comparativa de Alternativas Analizadas

Antes de definir la solución, evalué tres alternativas técnicas:

| Criterio | Alternativa 1: Smart Hike (Seleccionada) | Alternativa 2: GeoReport Urbano | Alternativa 3: Explorador PokéAPI |
|---|---|---|---|
| **Sensores y Hardware** | Integra GPS, acelerómetro y magnetómetro en tiempo real. | Requiere cámara y GPS, pero depende de almacenamiento multimedia pesado. | No utiliza sensores físicos del dispositivo. |
| **Consumo de API** | Consume Open-Meteo REST sin necesidad de llaves privadas ni cuotas. | Requiere servidor backend y base de datos externa con autenticación. | Solo consulta catálogo estático sin procesamiento contextual. |
| **Regla de Negocio** | Calcula un Índice de Seguridad (0-100) cruzando altitud, clima y esfuerzo físico. | Clasifica reportes por cercanía geográfica. | Compara estadísticas base de personajes. |

### Justificación y Propuesta de Valor

Seleccioné **Smart Hike Quito** porque combina de forma directa el hardware del teléfono con datos meteorológicos externos sin depender de credenciales sensibles o servidores de pago. El aporte principal de la aplicación no es mostrar datos crudos del clima, sino transformar la altitud GPS, la temperatura, el viento, la precipitación y la actividad física en un diagnóstico claro de riesgo con recomendaciones accionables.

---

## 2. Funcionalidades Principales

1. **Evaluación de Seguridad en Ruta (`SafetyScoreEngine`):** Calcula un puntaje sobre 100 puntos y clasifica el entorno en tres niveles: `RUTA ÓPTIMA` (80-100), `PRECAUCIÓN` (50-79) y `PELIGRO / POSPONER` (0-49).
2. **Telemetría Ambiental en Tiempo Real:** Obtiene latitud, longitud y altitud mediante el GPS del dispositivo y consulta temperatura, velocidad del viento y precipitación actual a través de la API de Open-Meteo.
3. **Simulador de Escenarios de Altitud:** Permite probar el comportamiento del motor de riesgo en puntos de alta montaña como el Rucu Pichincha (4696 m) o el Parque Metropolitano (2850 m) sin necesidad de desplazarse físicamente.
4. **Podómetro y Brújula por Sensores Físicos:** Utiliza el acelerómetro para detectar pasos mediante picos de aceleración neta, estima distancia recorrida (km) y gasto energético (kcal), y emplea el magnetómetro para mostrar el rumbo cardinal en grados (`0° - 360°`).
5. **Bitácora Local Persistente:** Permite guardar evaluaciones con el nombre del sendero en el almacenamiento interno del teléfono para consultar el historial sin conexión.
6. **Gestión de Estados y Errores:** Controla pantallas de carga, permisos de ubicación denegados, GPS apagado, fallos de red en la API y ausencia de sensores de movimiento.

---

## 3. Arquitectura de la Solución

El proyecto aplica una separación de responsabilidades en cuatro capas dentro de `lib/`:

```text
+-------------------------------------------------------------------+
|                        CAPA DE PRESENTACIÓN                       |
|                                                                   |
|  lib/screens/home_screen.dart      (Diagnóstico y clima actual)   |
|  lib/screens/tracker_screen.dart   (Podómetro, brújula y guarda)  |
|  lib/screens/history_screen.dart   (Bitácora local persistente)   |
+---------------------------------+---------------------------------+
                                  |
                                  v
+-------------------------------------------------------------------+
|                   CAPA DE ESTADO Y CONTROLADOR                    |
|                                                                   |
|  lib/providers/hike_controller.dart (ChangeNotifier)              |
|  Coordina suscripciones a streams, estados de carga y errores     |
+----------------+---------------------------------+----------------+
                 |                                 |
                 v                                 v
+---------------------------------+ +-------------------------------+
|    CAPA DE LÓGICA DE NEGOCIO    | |       CAPA DE SERVICIOS       |
|                                 | |                               |
|  lib/logic/                     | |  lib/services/                |
|  safety_score_engine.dart       | |  - weather_service.dart       |
|  (Reglas de penalización y      | |  - sensor_location_service.dart|
|   clasificación de riesgo)      | |  - storage_service.dart       |
+---------------------------------+ +-------------------------------+
```

### Regla de Negocio Implementada

El motor `SafetyScoreEngine` parte de una base de 100 puntos y aplica penalizaciones acumulativas:

- **Precipitación:** Resta 35 puntos si supera 2.0 mm (lluvia fuerte) o 15 puntos si supera 0.2 mm (llovizna).
- **Viento:** Resta 25 puntos si supera 35.0 km/h o 10 puntos si supera 20.0 km/h.
- **Temperatura:** Resta 15 puntos si es inferior a 7.0 °C (riesgo de hipotermia) o superior a 28.0 °C (golpe de calor).
- **Altitud y Frío Combinado:** Resta 10 puntos adicionales si la altitud supera los 3200 m con temperatura menor a 10.0 °C.
- **Esfuerzo Físico:** Resta 5 puntos si se superan los 5000 pasos bajo temperaturas mayores a 24.0 °C, recomendando hidratación adicional.

---

## 4. Tecnologías, APIs y Sensores Utilizados

- **Flutter y Dart (SDK 3.x):** Framework principal de desarrollo multiplataforma y lenguaje tipado para la interfaz Material 3 y la lógica asíncrona (`Future` y `Stream`).
- **Open-Meteo Forecast API (`http`):** Servicio REST meteorológico utilizado para obtener variables actuales (`temperature_2m`, `wind_speed_10m`, `precipitation`, `weather_code`) mediante coordenadas geográficas, con tiempo de espera controlado (`timeout` de 10 segundos) y validación de estructura JSON.
- **GPS del Dispositivo (`geolocator`):** Gestiona la verificación del servicio de ubicación, solicitud de permisos en tiempo de ejecución y obtención de coordenadas y altitud de alta precisión (`LocationAccuracy.high`).
- **Acelerómetro y Magnetómetro (`sensors_plus`):**
  - *Acelerómetro (`accelerometerEventStream`):* Calcula la magnitud vectorial \(\sqrt{x^2 + y^2 + z^2}\) y detecta pasos cuando la aceleración supera el umbral de \(12.2\text{ m/s}^2\) con un filtro temporal de 320 ms para evitar falsos positivos.
  - *Magnetómetro (`magnetometerEventStream`):* Calcula el ángulo azimutal mediante `atan2(y, x)` convertido a grados sexagesimales para determinar la orientación cardinal (`N`, `NE`, `E`, `SE`, `S`, `SO`, `O`, `NO`).
- **Almacenamiento Local (`shared_preferences`):** Serializa y deserializa en formato JSON la lista de rutas evaluadas (`HikeRecord`) para mantener persistencia local entre sesiones.

---

## 5. Decisiones Técnicas Documentadas

| Decisión Técnica | Alternativas Evaluadas | Elección y Justificación | Consecuencias |
|---|---|---|---|
| **1. Proveedor meteorológico sin API Key** | OpenWeatherMap (requiere clave privada) vs. Open-Meteo (abierta). | Se eligió **Open-Meteo** para evitar exponer credenciales en el código fuente o depender de límites de suscripción. | Mayor seguridad en el repositorio público y respuesta inmediata sin configuración adicional. |
| **2. Gestión de estado nativa con ChangeNotifier** | Bloc, Riverpod y ChangeNotifier con AnimatedBuilder. | Se eligió **ChangeNotifier** centralizado en `HikeController` por su claridad arquitectónica y bajo acoplamiento sin dependencias externas pesadas. | Código fácil de depurar, probar mediante inyección de dependencias y explicar en detalle. |
| **3. Algoritmo propio de podómetro por umbral** | Librería externa de conteo de pasos vs. procesamiento directo del acelerómetro. | Se implementó el cálculo de magnitud euclidiana con ventana anti-rebote de 320 ms sobre `sensors_plus`. | Control total sobre la sensibilidad del sensor y disponibilidad de un modo de simulación manual para pruebas en escritorio. |

---

## 6. Validación y Pruebas Realizadas

Se ejecutaron pruebas automatizadas mediante `flutter test` (`test/widget_test.dart`) y validación directa en dispositivo físico Android:

| Caso de Prueba | Tipo | Entrada / Condición | Resultado Esperado | Resultado Observado | Corrección Aplicada |
|---|---|---|---|---|---|
| **1. Clima despejado en ciudad** | Normal | Temp: 18 °C, Viento: 8 km/h, Lluvia: 0 mm, Altitud: 2800 m | Puntaje 100/100 y clasificación `RUTA ÓPTIMA`. | Puntaje 100/100 mostrado en verde con recomendación favorable. | Ninguna. |
| **2. Condición adversa en alta montaña** | Normal | Temp: 5 °C, Viento: 40 km/h, Lluvia: 4.5 mm, Altitud: 4200 m | Puntaje menor a 50 y clasificación `PELIGRO / POSPONER`. | Puntaje 15/100 en rojo con alertas detalladas de lluvia, viento y frío. | Se ajustó `clamp(0, 100)` para evitar puntajes negativos. |
| **3. Conteo de pasos y brújula en ruta** | Normal | Caminata con teléfono en mano y giro de orientación | Incremento progresivo de pasos, distancia, calorías y rumbo cardinal. | 424 pasos (0.32 km, 19 kcal) y rumbo `292° O` registrados en tiempo real. | Se agregó filtro de 320 ms para evitar doble conteo por vibración. |
| **4. Permiso de ubicación denegado** | Error | Usuario rechaza el permiso de GPS al iniciar la app | Mensaje descriptivo sin cierre inesperado y opción de recuperación. | Pantalla controlada con aviso claro y botón de coordenadas alternativas. | Se incorporó botón de simulación para operar sin GPS activo. |
| **5. Fallo de conexión con API de clima** | Error | Dispositivo sin acceso a internet durante la consulta HTTP | Captura de excepción de red y mensaje informativo al usuario. | Se muestra el error de conexión con botón para reintentar consulta. | Se añadió `timeout(Duration(seconds: 10))` en `WeatherService`. |

---

## 7. Registro de Uso Responsable de Inteligencia Artificial

Durante el desarrollo se utilizó asistencia de inteligencia artificial como apoyo para estructuración arquitectónica, revisión de manejo asíncrono y redacción de pruebas, verificando y comprendiendo cada módulo implementado:

| Aspecto | Interacción 1: Arquitectura y Regla de Negocio | Interacción 2: Procesamiento de Sensores | Interacción 3: Manejo de Contexto Asíncrono |
|---|---|---|---|
| **Consulta o Problema** | Definir cómo transformar datos meteorológicos y de altitud en una decisión útil para senderistas en Quito. | Implementar conteo de pasos y orientación cardinal a partir de los eventos crudos de `sensors_plus`. | Resolver advertencia del analizador estático al mostrar un `SnackBar` después de guardar datos de forma asíncrona. |
| **Evaluación de Propuesta** | La propuesta inicial sugería múltiples pantallas complejas con mapas externos de pago. | Se propuso detectar picos simples de aceleración sin filtro temporal, lo que duplicaba pasos al agitar el teléfono. | Se identificó el uso de `BuildContext` tras una operación `await` en el diálogo de guardado. |
| **Decisión Tomada** | Se simplificó a tres pantallas funcionales con navegación inferior y consumo gratuito de Open-Meteo. | Se modificó el algoritmo añadiendo un intervalo mínimo de 320 ms entre pasos y cálculo de rumbo con magnetómetro. | Se capturó `ScaffoldMessenger.of(context)` antes del `await` y se verificó `mounted` antes de notificar. |
| **Validación** | Comprobado en dispositivo físico obteniendo coordenadas reales (`-0.2744, -78.5503`) y puntaje en tiempo real. | Validado en la pestaña Monitor registrando caminatas reales y cambios de orientación cardinal. | Verificado mediante `flutter analyze` eliminando la advertencia de contexto asíncrono. |

---

## 8. Capturas de Pantalla en Dispositivo Físico

| Pantalla Principal (Seguridad) | Opciones de Simulación y GPS |
|:---:|:---:|
| <img src="https://github.com/user-attachments/assets/7da2a137-ce77-49fb-b9fc-73fd5bc5e8f5" width="160" alt="Pantalla principal de seguridad" /> | <img src="https://github.com/user-attachments/assets/dc7c114f-ecb0-49e7-9613-3fcc301daed1" width="160" alt="Opciones de simulación y GPS" /> |

| Monitor de Sensores en Reposo | Podómetro y Brújula en Ejecución |
|:---:|:---:|
| <img src="https://github.com/user-attachments/assets/da8405cd-5f67-4d68-b354-a6468eb4eb29" width="160" alt="Monitor de sensores en reposo" /> | <img src="https://github.com/user-attachments/assets/efe992f5-580d-436f-bb03-8e2532ba2565" width="160" alt="Podómetro y brújula en ejecución" /> |

---

## 9. Instalación y Ejecución

### Requisitos Previos

- Flutter SDK (3.x o superior) y Dart SDK.
- Android SDK / Android Studio para compilación de APK.
- Dispositivo Android físico con GPS, acelerómetro y magnetómetro.

### Pasos de Ejecución

1. Clonar el repositorio:

   ```bash
   git clone https://github.com/MaCaReNo26/Aplicaci-n-Flutter-.git
   cd Aplicaci-n-Flutter-
   ```

2. Instalar las dependencias del proyecto:

   ```bash
   flutter pub get
   ```

3. Ejecutar análisis estático y pruebas unitarias/de widgets:

   ```bash
   flutter analyze
   flutter test
   ```

4. Ejecutar en dispositivo físico conectado por USB:

   ```bash
   flutter run
   ```

5. Generar la APK instalable de producción:

   ```bash
   flutter build apk --release
   ```

   El archivo generado se encuentra en `build/app/outputs/flutter-apk/app-release.apk`.

---

## 10. Limitaciones y Mejoras Futuras

### Limitaciones Actuales

- El conteo de pasos mediante acelerómetro depende de la posición en la que el usuario sostenga el teléfono y utiliza una longitud de zancada promedio fija de 0.75 metros.
- La consulta meteorológica requiere conexión a internet para actualizar el pronóstico en tiempo real, aunque el historial de rutas y los sensores operan sin conexión.

### Mejoras Futuras

- Incorporar un mapa interactivo con trazado de polilíneas del recorrido utilizando las muestras periódicas del GPS.
- Calibrar automáticamente la longitud de paso según la estatura ingresada por el usuario y añadir alertas sonoras o por vibración cuando el índice de seguridad caiga por debajo de 50 puntos.
