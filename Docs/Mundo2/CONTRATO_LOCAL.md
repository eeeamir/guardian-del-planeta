# Contrato local M2 (propuesta)
- guardian_bosque.gd extiende el Guardián de M1 exclusivamente en instancias M2; Q y clic no cambian M1.
- objetivo_bosque: recibir_herramienta(modo: String) -> Dictionary {ok, estado, texto}; completo() -> bool; cambiado(objetivo, completado); aviso_incendio y aviso_corte. Estados 0/1/2, IDs únicos por nivel. Dependencias verificadas por nivel_bosque.
- nivel_bosque extiende nivel_base; IDs 2-1, 2-2, 2-3; snapshot extra con fase_bosque, objetivos_bosque, danos_bosque, modo_forestal. No cambia singleton ni formato global.
- Decoración y colisiones locales. Reutiliza HUD, baliza, residuo, estación, dispensador, recolectables, vida, XP y Progreso de M1.
- M3 no depende de estos archivos. Antes de cambiar sistemas comunes, coordinar contrato general con ambos equipos.
