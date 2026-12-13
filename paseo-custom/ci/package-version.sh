# Eseguito con sh -e all'interno dell'immagine da verificare.
package=$1
if [ "$package" = '@getpaseo/server' ] && [ -f /opt/paseo/packages/server/package.json ]; then
  manifest=/opt/paseo/packages/server/package.json
else
  manifest="$(npm root -g)/$package/package.json"
fi

node -e '
  const [path, expected] = process.argv.slice(1);
  const {name, version} = require(path);
  if (name !== expected || typeof version !== "string" || !version.trim()) {
    throw new Error("Nome o versione non validi per " + expected + " in " + path);
  }
  console.log(version);
' "$manifest" "$package"
