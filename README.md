## PROYECTO PROGRAMACION MOVIL - GRUPO 5

# Participantes
- Victor Joel Suazo López (Persona A - Codigo/Servicios)
- José Armando Cartagena Mendoza (Persona B - Codigo/UI)
- Giselle Argentina Salgado Hernández (Persona C - Documentación)
- 
## Tema Principal: Subasta Solidaria

Proyecto de generacion de Aplicacion móvil desarrollada en Flutter y Firebase para gestionar subastas benéficas en tiempo real.

## Funciones principales
- Autenticacion real con Firebase Authentication.
- Publicacion de artículos donados con imagenes locales.
- Ofertas en tiempo real mediante transacciones de Cloud Firestore.
- Contador regresivo en vivo y notificaciones locales cuando superan la oferta.
- Busqueda, filtrado por categoría y ordenamiento por monto.
- Historial de subastas cerradas con identificación del ganador.
- Diseño adaptativo: NavigationBar en telefono y NavigationRail en tablet/escritorio.

## Tecnologias
- Flutter / Dart
- Firebase Core, Firebase Authentication, Cloud Firestore
- SharedPreferences
- flutter_local_notifications

## Estructura del proyecto
- `lib/models/`: Usuario, Subasta, Oferta.
- `lib/pages/`: Login, Inicio, Detalle, Publicar, Siguiendo, Historial.
- `lib/widgets/`: SubastaCard, ContadorRegresivo, GanadorTexto, AppButton, AppTextField.
- `lib/services/`: AuthService, SubastaService, NotificacionService, PrefsService.
- `assets/images/`: Imagenes locales de los artículos.

## Configuracion
1. Extraer en maquina o clonar el repositorio
2. Ejecutar `flutter pub get`.
3. Verificar que `android/app/google-services.json` y `lib/firebase_options.dart` esten presentes.
4. Ejecutar `flutter run`.

## Uso de Inteligencia Artificial
La IA se utilizo para validar compatabilidad al momento de que se extraia las ultimas versiones del repositorio, ya que en ocasiones teniamos que validar las versiones correctas de cada dependencia o paquete que se utiliza durante la codificacion

