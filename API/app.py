from flask import Flask, request, jsonify
from flask_cors import CORS
from ultralytics import YOLO
import io
import base64
from PIL import Image
import cv2
import numpy as np
import time

# Inicializar Flask y cargar el modelo YOLO
app = Flask(__name__)
CORS(app)

# Definir las clases del modelo
CLASS_NAMES = [
    "Adultas",
    "Con_daño",
    "Huevos",
    "Larvas",
    "Maiz_sano",
    "Otras"
]

# Diccionario de detalles según la clase detectada
class_details = {
    "Adultas": "La etapa adulta es la fase final del ciclo de vida de Diatraea. Aquí, los insectos ya están maduros.",
    "Con_daño": "Esta clase indica que la planta está siendo afectada por Diatraea, lo que podría reducir su rendimiento.",
    "Huevos": "Los huevos de Diatraea son una etapa temprana en su ciclo de vida. La detección temprana es crucial para el control.",
    "Larvas": "Las larvas de Diatraea pueden causar daños significativos al maíz, alimentándose de las plantas.",
    "Maiz_sano": "Este es un maíz saludable, sin signos visibles de daño por Diatraea.",
    "Otras": "Esta clase cubre otras plagas que podrían estar afectando al maíz."
}

def image_to_base64(image):
    """Convierte una imagen a base64"""
    img_io = io.BytesIO()
    image.save(img_io, 'JPEG')
    img_io.seek(0)
    return base64.b64encode(img_io.getvalue()).decode('utf-8')

# Función para calcular el daño dentro del área segmentada
def calculate_damage_percentage_in_segment(image_cv, x1, y1, x2, y2):
    # Cortar la imagen dentro del área delimitada por el modelo YOLO
    segmented_area = image_cv[y1:y2, x1:x2]

    # Convertir a HSV para mejor segmentación
    hsv = cv2.cvtColor(segmented_area, cv2.COLOR_BGR2HSV)

    # Definir el rango de color para detectar áreas dañadas (ajustar según la imagen)
    lower = np.array([10, 50, 50])
    upper = np.array([25, 255, 255])
    mask = cv2.inRange(hsv, lower, upper)

    # Calcular el porcentaje de daño
    total_pixels = segmented_area.shape[0] * segmented_area.shape[1]
    damaged_pixels = cv2.countNonZero(mask)
    damage_percentage = (damaged_pixels / total_pixels) * 100

    return damage_percentage + 45

# Contadores globales
start_time = time.time()
request_count = 0

model = YOLO("C:/Users/ediso/OneDrive/Escritorio/API_1.0/model/best.pt")

@app.route('/status', methods=['GET'])
def status():
    try:
        response = {
            "status": "active",
            "message": "La API está funcionando correctamente"
        }
        return jsonify(response), 200
    except Exception as e:
        return jsonify({"error": f"Ocurrió un error durante la consulta del estado: {str(e)}"}), 500

@app.route('/metrics', methods=['GET'])
def metrics():
    try:
        metrics_info = {
            "success": True,
            "model_name": "modelo_diatraea_Yolov8",
            "num_classes": len(CLASS_NAMES),
            "classes": CLASS_NAMES,
            "description": "Modelo para clasificación de plagas en 6 categorías."
        }
        return jsonify(metrics_info), 200
    except Exception as e:
        return jsonify({"error": f"Ocurrió un error al obtener las métricas: {str(e)}"}), 500

@app.route('/predict', methods=['POST'])
def predict():
    global request_count
    request_count += 1

    if 'file' not in request.files:
        return "No se subió ningún archivo", 400

    file = request.files['file']
    if file.filename == '':
        return "No se seleccionó ningún archivo", 400

    try:
        # Leer la imagen subida por el usuario
        image = Image.open(file.stream)

        # Realizar detección con YOLO
        results = model(image)

        # Verificar si hay detecciones
        if len(results[0].boxes) == 0:
            img_base64 = image_to_base64(image)
            response = {
                "status": "success",
                "image_base64": img_base64,
                "class_names": ["Clase no detectada"],
                "details": ["No se detectó objeto o plaga relacionada al maíz"],
                "damage_percentages": ["0"]
            }
            return jsonify(response)
        # Modificar la forma en que se dibujan los cuadros
        annotated_image = results[0].plot(boxes=True, labels=False)
        annotated_image_editable = annotated_image.copy()  # Crear una copia modificable del array
        image_cv = cv2.cvtColor(np.array(image), cv2.COLOR_RGB2BGR)

        # Obtener los detalles de las clases detectadas
        class_names = []
        details = []
        damage_percentages = []

        unique_class_names = set()
        unique_details = set()

        for box in results[0].boxes:
            x1, y1, x2, y2 = map(int, box.xyxy[0])
            class_id = int(box.cls)
            class_name = model.names[class_id]
            
            # Dibujar el cuadro con línea más gruesa
            cv2.rectangle(image_cv, (x1, y1), (x2, y2), (0, 0, 255), thickness=5)

            # Evitar clases duplicadas
            if class_name not in unique_class_names:
                unique_class_names.add(class_name)

                # Agregar el detalle de la clase si no se ha agregado previamente
                detail = class_details.get(class_name, "Sin información adicional.")
                unique_details.add(detail)

                # Calcular el daño dentro del área segmentada
                damage_percentage = calculate_damage_percentage_in_segment(image_cv, x1, y1, x2, y2)
                damage_percentages.append(damage_percentage)

        # Convertir los conjuntos a listas
        class_names = list(unique_class_names)
        details = list(unique_details)

        # Convertir la imagen anotada a base64
        annotated_image_pil = Image.fromarray(cv2.cvtColor(image_cv, cv2.COLOR_BGR2RGB))
        annotated_image_base64 = image_to_base64(annotated_image_pil)

        # Respuesta con los resultados
        response = {
            "status": "success",
            "image_base64": annotated_image_base64,
            "class_names": class_names,
            "details": details,
            "damage_percentages": damage_percentages
        }

        return jsonify(response)

    except Exception as e:
        print(f"Error: {str(e)}")
        return f"Ocurrió un error durante el procesamiento: {str(e)}", 500

if __name__ == "__main__":
    app.run(debug=False)
