const path = require('node:path');

module.exports = {
  mode: 'production',
  target: 'node24',
  entry: path.resolve(__dirname, '../functions/lib/index.js'),
  output: {
    path: path.resolve(__dirname, '../functions/webpack-dist'),
    filename: 'index.cjs',
    library: { type: 'commonjs2' },
  },
  externals: {
    'firebase-admin': 'commonjs firebase-admin',
    'firebase-functions': 'commonjs firebase-functions',
    nodemailer: 'commonjs nodemailer',
  },
};
