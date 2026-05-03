const { existsSync } = require('fs');
const { join } = require('path');

const possibleNames = [
  'libff_signals_native.so',
  'libff_signals_native.dylib',
  'ff_signals_native.dll',
  'ff_signals_native.so',
];

let nativeModule = null;

for (const name of possibleNames) {
  const fullPath = join(__dirname, name);
  if (existsSync(fullPath)) {
    try {
      nativeModule = require(fullPath);
      console.log(`✅ Module natif chargé: ${name}`);
      break;
    } catch (err) {
      console.warn(`⚠️ Erreur chargement ${name}:`, err.message);
    }
  }
}

if (!nativeModule) {
  console.warn('⚠️ Module natif non trouvé, utilisation du mode dégradé (sans analyses)');
  nativeModule = {
    analyzeInstrument: function() {
      return [];
    },
  };
}

module.exports = nativeModule;