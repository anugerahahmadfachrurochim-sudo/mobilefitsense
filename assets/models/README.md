# On-device motion model assets

This directory is an optional asset boundary for a TensorFlow Lite motion classifier. The repository can contain this README without the model binary. A missing binary means the app must not report that on-device inference ran; the backend motion fallback is a separate path.

## Expected artifact contract

| Property | Required value |
|---|---|
| File name | `motion_activity.tflite` |
| Model version | `motion-tflite-v1` |
| Input | Four normalized motion features |
| Output | Five class scores, ordered `walking`, `running`, `cycling`, `fitness`, `other` |
| Preprocessing authority | `machine-learning-fitsense/src/data/motion_features.py` and corresponding mobile adapter |

Feature ordering, normalization, sample window and output mapping must be versioned together. A matching file name alone does not prove compatibility.

## Inference lifecycle

```mermaid
flowchart TD
  A[Permission and sensor availability] --> B[Collect fixed sensor window]
  B --> C[Validate sample count and timestamps]
  C --> D[Apply versioned normalization]
  D --> E{Compatible TFLite artifact bundled?}
  E -->|No| F[Use supported backend fallback or show unavailable]
  E -->|Yes| G[Run local interpreter]
  G --> H[Validate finite output and expected class count]
  H --> I{Confidence and quality acceptable?}
  I -->|No| F
  I -->|Yes| J[Map stable class ID and localized label]
  F --> K[Retain source/model version in result]
  J --> K
```

## Adding or replacing a model

1. Obtain a reviewed artifact produced by the documented ML pipeline; do not fetch from an untrusted source.
2. Record provenance, dataset class, license, training code revision, runtime version, feature contract and evaluation limitations.
3. Verify input tensor shape, dtype, feature order, normalization and output labels against mobile and ML code.
4. Add artifact deliberately and ensure Flutter asset registration includes its path.
5. Add tests for normal output, malformed/NaN output, low confidence, missing file and inference failure.
6. Test phone and Wear OS targets for memory, latency, battery and thermal behavior.
7. Update model version and this document whenever preprocessing or class ordering changes.

## Safety and privacy

Motion classification is an activity estimate, not medical monitoring. Never infer heart rate, disease, health status or diagnosis from this artifact. Do not replace explicit activity selection where confirmation is required. Sensor samples are sensitive behavioral data: collect the minimum needed, state purpose/retention, and avoid raw samples in logs.

## Current limitation

The Python service documents `POST /motion/predict` as a backend fallback with its own model/version contract. `motion-baseline-v1` is not proof that the TFLite artifact exists or ran locally.
