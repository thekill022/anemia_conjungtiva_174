#!/usr/bin/env python3
"""
Convert Keras MobileNet model to TFLite format for Flutter integration.
Model: anemia_cnn (Conjunctiva analysis for anemia detection)
"""

import tensorflow as tf
import numpy as np
import os


def convert_keras_to_tflite(keras_path: str, output_path: str, optimize: bool = True):
    """
    Convert Keras model to TFLite format.

    Args:
        keras_path: Path to .keras or .h5 model file
        output_path: Path to save .tflite file
        optimize: Whether to apply optimizations (quantization)
    """
    print(f"Loading Keras model from: {keras_path}")
    model = tf.keras.models.load_model(keras_path)

    print("Model summary:")
    model.summary()

    # Get input shape for reference
    input_shape = model.input_shape
    print(f"\nModel input shape: {input_shape}")
    print(f"Model output shape: {model.output_shape}")

    # Convert to TFLite
    print("\nConverting to TFLite...")
    converter = tf.lite.TFLiteConverter.from_keras_model(model)

    if optimize:
        print("Applying optimizations (float16 quantization)...")
        converter.optimizations = [tf.lite.Optimize.DEFAULT]
        converter.target_spec.supported_types = [tf.float16]

    tflite_model = converter.convert()

    # Save the model
    print(f"\nSaving TFLite model to: {output_path}")
    with open(output_path, 'wb') as f:
        f.write(tflite_model)

    # Get file sizes for comparison
    keras_size = os.path.getsize(keras_path) / (1024 * 1024)
    tflite_size = os.path.getsize(output_path) / (1024 * 1024)

    print(f"\n{'='*50}")
    print(f"Conversion completed successfully!")
    print(f"{'='*50}")
    print(f"Original Keras model: {keras_size:.2f} MB")
    print(f"TFLite model: {tflite_size:.2f} MB")
    print(f"Compression ratio: {keras_size/tflite_size:.2f}x")

    # Test inference
    print("\nTesting inference...")
    interpreter = tf.lite.Interpreter(model_path=output_path)
    interpreter.allocate_tensors()

    input_details = interpreter.get_input_details()
    output_details = interpreter.get_output_details()

    print(f"TFLite input shape: {input_details[0]['shape']}")
    print(f"TFLite output shape: {output_details[0]['shape']}")

    # Create dummy input
    dummy_input = np.zeros(input_details[0]['shape'], dtype=np.float32)
    interpreter.set_tensor(input_details[0]['index'], dummy_input)
    interpreter.invoke()
    output = interpreter.get_tensor(output_details[0]['index'])

    print(f"Test output shape: {output.shape}")
    print(f"Test output values: {output}")
    print("\nInference test passed!")

    return output_path


if __name__ == "__main__":
    import argparse

    parser = argparse.ArgumentParser(
        description="Convert Keras MobileNet model to TFLite for anemia detection"
    )
    parser.add_argument(
        "--input", "-i",
        default=r"C:\Users\HP\Downloads\anemia_cnn (1).keras",
        help="Path to input Keras model"
    )
    parser.add_argument(
        "--output", "-o",
        default=r"C:\Users\HP\StudioProjects\final_ucp\assets\models\conjunctiva_mobilenet.tflite",
        help="Path to output TFLite model"
    )
    parser.add_argument(
        "--no-optimize",
        action="store_true",
        help="Disable optimization (quantization)"
    )

    args = parser.parse_args()

    convert_keras_to_tflite(
        keras_path=args.input,
        output_path=args.output,
        optimize=not args.no_optimize
    )
