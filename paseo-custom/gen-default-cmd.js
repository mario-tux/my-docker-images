// Converte BASE_DEFAULT_CMD in uno snippet shell che, incluso con ".",
// antepone a "$@" l'ENTRYPOINT originale di Paseo e usa il suo CMD quando il
// container viene avviato senza argomenti, preservando gli argomenti così come
// sono.
//
// Formati accettati (opzionalmente con prefisso "base64:"):
//   {"entrypoint":[...],"cmd":[...]}  ENTRYPOINT e CMD dell'immagine base (CI)
//   ["node","server.js"]              solo CMD, come array JSON
//   npm start                         solo CMD, diviso sugli spazi
const fs = require("fs");
const path = require("path");

const out = process.argv[2];
let raw = (process.env.BASE_DEFAULT_CMD || "").trim();

if (raw.startsWith("base64:")) {
  raw = Buffer.from(raw.slice("base64:".length), "base64").toString("utf8").trim();
}

const fail = (msg) => {
  console.error(msg);
  process.exit(1);
};

const toArgs = (value, name) => {
  if (value == null) return [];
  if (!Array.isArray(value) || !value.every((a) => typeof a === "string")) {
    fail(`BASE_DEFAULT_CMD: "${name}" deve essere un array JSON di stringhe`);
  }
  return value;
};

let entrypoint = [];
let cmd = [];
if (raw.startsWith("{")) {
  const parsed = JSON.parse(raw);
  entrypoint = toArgs(parsed.entrypoint, "entrypoint");
  cmd = toArgs(parsed.cmd, "cmd");
} else if (raw.startsWith("[")) {
  cmd = toArgs(JSON.parse(raw), "cmd");
} else {
  cmd = raw.split(/\s+/).filter(Boolean);
}

if (entrypoint.length === 0 && cmd.length === 0) {
  fail('BASE_DEFAULT_CMD è vuoto: passa --build-arg BASE_DEFAULT_CMD="npm start" (o un oggetto JSON con entrypoint/cmd)');
}

const quote = (a) => "'" + a.replace(/'/g, "'\\''") + "'";
const words = (args) => args.map(quote).join(" ");

let script = "";
if (cmd.length > 0) {
  script += `if [ $# -eq 0 ]; then set -- ${words(cmd)}; fi\n`;
}
if (entrypoint.length > 0) {
  script += `set -- ${words(entrypoint)} "$@"\n`;
}
script += `BASE_HAS_ENTRYPOINT=${entrypoint.length > 0 ? 1 : 0}\n`;

fs.mkdirSync(path.dirname(out), { recursive: true });
fs.writeFileSync(out, script);
console.log("Entrypoint base: " + JSON.stringify(entrypoint));
console.log("Cmd base: " + JSON.stringify(cmd));
