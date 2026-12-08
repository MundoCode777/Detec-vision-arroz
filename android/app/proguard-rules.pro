# Reglas de R8 para la versión release de ArrozVision.

# TensorFlow Lite (tflite_flutter): el código nativo llama a estas clases
# por reflexión, así que R8 no debe renombrarlas ni quitarlas.
-keep class org.tensorflow.lite.** { *; }
-keepclassmembers class org.tensorflow.lite.** { *; }

# El delegado de GPU es opcional y no se incluye en la app: se ignoran
# las referencias a sus clases para que R8 no falle.
-dontwarn org.tensorflow.lite.gpu.**
