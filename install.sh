#!/bin/zsh
# Instala Nube Tune en REAPER (macOS) como enlace: los cambios del repo se ven al volver a insertar el FX.
# También instala el ayudante (mueve la reproducción con un clic en el editor de notas) y lo arranca;
# el ayudante queda en Scripts/__startup.lua para arrancar con REAPER, como acción aparte: con dofile compartiría el
# script de arranque (y su gmem_attach) con otros ayudantes, como el de Nube Sampler, y se pisarían la memoria.
set -e
RES="$HOME/Library/Application Support/REAPER"
cd "$(dirname "$0")"
mkdir -p "$RES/Effects/Nube Tune" "$RES/Scripts/Nube Tune"
ln -sf "$PWD/nube_tune.jsfx" "$RES/Effects/Nube Tune/nube_tune.jsfx"
ln -sf "$PWD/Nube Tune - ayudante.lua" "$RES/Scripts/Nube Tune/Nube Tune - ayudante.lua"
# siempre aquí (no se deja al ayudante: si ya corría otro, salía sin registrarse); una línea vieja con dofile se quita
SU="$RES/Scripts/__startup.lua"
[ -f "$SU" ] && perl -0pi -e 's/\n?-- Nube Tune - ayudante \(mover la reproducción desde el plugin\)\ndofile\(\[\[[^\n]*Nube Tune - ayudante\.lua\]\]\)\n?/\n/g' "$SU"
grep -qsF 'Nube Tune - ayudante.lua]], true)' "$SU" || printf '\n-- Nube Tune - ayudante (mover la reproduccion desde el plugin), como accion aparte (con dofile compartiria la\n-- memoria gmem de este script con otros ayudantes)\ndo local id = reaper.AddRemoveReaScript(true, 0, [[%s]], true); if id ~= 0 then reaper.Main_OnCommand(id, 0) end end\n' "$RES/Scripts/Nube Tune/Nube Tune - ayudante.lua" >> "$SU"
grep -qsF 'Nube Tune - ayudante.lua]], true)' "$SU" || { echo "ERROR: el ayudante no quedó en Scripts/__startup.lua"; exit 1; }
if pgrep -xq REAPER; then
  /Applications/REAPER.app/Contents/MacOS/REAPER -nonewinst "$RES/Scripts/Nube Tune/Nube Tune - ayudante.lua" >/dev/null 2>&1 &
  echo "Ayudante corriendo (y agregado al arranque de REAPER)."
else
  echo "El ayudante arrancará la próxima vez que abras REAPER."
fi
echo "Listo: en REAPER busca \"Nube Tune\" en el navegador de FX (JS: Nube Tune)."
