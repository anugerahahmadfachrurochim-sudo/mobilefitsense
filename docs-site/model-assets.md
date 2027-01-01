---
layout: default
title: On-device motion model
---
# On-device motion model

The optional local artifact contract is `motion_activity.tflite`, version `motion-tflite-v1`, with four normalized motion inputs and five outputs ordered walking, running, cycling, fitness, other. The binary is not implied by this contract. Missing or incompatible assets must use a supported backend fallback or show unavailable state.

Version feature order, normalization, sampling window and output mapping together. Include artifact provenance, runtime compatibility, missing-file behavior and privacy constraints in the model release notes.
