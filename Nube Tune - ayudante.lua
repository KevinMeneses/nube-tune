-- Nube Tune - ayudante: deja que el plugin mueva la reproducción con un clic en el editor de notas.
-- Un JSFX no puede mover el cursor de REAPER; el plugin escribe el tiempo pedido en la memoria compartida
-- "NubeTune" (gmem[0] = segundos, gmem[1] = número de pedido) y este script, en segundo plano, lo aplica.
-- gmem[2] = latido (time_precise): así el plugin sabe si el ayudante está corriendo.
-- La primera vez se agrega a Scripts/__startup.lua para arrancar solo con REAPER.

-- arranque con REAPER, antes de mirar si ya hay otro corriendo (si no, una copia que arranca con otra viva no se
-- registraba). Como accion aparte, no con dofile: gmem_attach vale para todo un script, y en __startup.lua los
-- ayudantes cargados con dofile comparten uno (con el de Nube Sampler, este escribia su latido en la memoria de aquel
-- y leia la de aquel como pedidos: movia el cursor solo). Una linea vieja con dofile se cambia por la nueva.
local me = debug.getinfo(1, "S").source:sub(2)
local su = reaper.GetResourcePath() .. "/Scripts/__startup.lua"
local f = io.open(su); local txt = f and f:read("a") or ""; if f then f:close() end
local new = txt:gsub("\n?%-%- Nube Tune %- ayudante %(mover la reproducci\195\179n desde el plugin%)\ndofile%(%[%[[^\n]-Nube Tune %- ayudante%.lua%]%]%)\n?", "\n")
if not new:find("Nube Tune - ayudante.lua]], true)", 1, true) then
  new = new .. "\n-- Nube Tune - ayudante (mover la reproduccion desde el plugin), como accion aparte (con dofile compartiria la\n"
            .. "-- memoria gmem de este script con otros ayudantes)\n"
            .. "do local id = reaper.AddRemoveReaScript(true, 0, [[" .. me .. "]], true); if id ~= 0 then reaper.Main_OnCommand(id, 0) end end\n"
end
if new ~= txt then f = io.open(su, "w"); if f then f:write(new); f:close() end end

reaper.gmem_attach("NubeTune")
local hb = reaper.gmem_read(2)
if hb > 0 and math.abs(reaper.time_precise() - hb) < 1 then return end   -- ya hay uno corriendo
reaper.gmem_write(2, reaper.time_precise())   -- latido ya: una copia que arranque justo despues lo ve y sale

local last = reaper.gmem_read(1)
local function loop()
  reaper.gmem_write(2, reaper.time_precise())
  local id = reaper.gmem_read(1)
  if id ~= last then
    last = id
    reaper.SetEditCurPos(math.max(reaper.gmem_read(0), 0), false, true)   -- con reproducción: salta ahí
  end
  reaper.defer(loop)
end
loop()
