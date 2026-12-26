# Motion model assets

Place the validated `motion_activity.tflite` artifact here before enabling the
TFLite runner in production.

Required model contract:

- input: four normalized motion features;
- output: five scores ordered as `walking`, `running`, `cycling`, `fitness`,
  `other`;
- model version: `motion-tflite-v1`;
- preprocessing must match `ml/src/data/motion_features.py`.
