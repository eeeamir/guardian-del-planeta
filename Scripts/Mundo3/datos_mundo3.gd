class_name DatosMundo3
extends RefCounted
## Parámetros del Mundo 3 (Ciudad sin aire).
## TODOS los valores de esta clase son PROPUESTA: el GDD no fija consumos,
## impactos, XP ni desbloqueos del Mundo 3. Se reúnen aquí para que el
## diseñador los ajuste en un solo lugar (ver Docs/Mundo3/PARAMETROS_M3.md).

# ------------------------------------------------------------ Herramientas
## Identificadores estables de las herramientas (contrato propuesto).
const LIMPIEZA: String = "limpieza"
const SEMBRADOR: String = "sembrador"
const PURIFICADOR: String = "purificador"
const RED: String = "red"
const ESTABILIZADOR: String = "estabilizador"
## Orden de los botones del HUD (Modo1..Modo5).
const ORDEN_HERRAMIENTAS: Array[String] = [LIMPIEZA, SEMBRADOR, PURIFICADOR, RED, ESTABILIZADOR]
const NOMBRE_HERRAMIENTA: Dictionary = {
	LIMPIEZA: "Limpieza", SEMBRADOR: "Sembrador", PURIFICADOR: "Purificador",
	RED: "Red", ESTABILIZADOR: "Estabilizador",
}

# ------------------------------------------------------------ Filtro (máscara)
## Aire limpio que guarda la máscara del Guardián (0 a 100).
const FILTRO_MAXIMO: float = 100.0
## Cada disparo del purificador llena el filtro con el humo absorbido.
const FILTRO_POR_DISPARO: float = 6.0
## Gasto por segundo al respirar dentro de una nube de smog.
const FILTRO_EN_SMOG: float = 7.0
## Por debajo de este valor se avisa al jugador.
const FILTRO_BAJO: float = 25.0
## Con el filtro agotado el Guardián tose y camina más lento (sin perder vida).
const FACTOR_VELOCIDAD_SIN_FILTRO: float = 0.6  # lo aplica el sistema de manchas del Guardián
## Estación de filtrado: recarga gratuita hasta este valor (alternativa sin oxígeno).
const FILTRO_ESTACION_GRATIS: float = 60.0
## Dispensador de filtros: oxígeno que cuesta un filtro completo.
const OXIGENO_POR_FILTRO: int = 2
## Filtro nuevo suelto (pickup).
const FILTRO_RECOGIBLE: float = 40.0

# ------------------------------------------------------------ Objetivos
const GOLPES_NUBE_PEQUENA: int = 2
const GOLPES_NUBE_GRANDE: int = 4
const GOLPES_ROBOT_EMISOR: int = 3
const GOLPES_SABOTEADOR: int = 2
const GOLPES_ESCUDO_GENERADOR: int = 3
const GOLPES_NUCLEO_SMOG: int = 6
## Filtro que consume encender una torre de aire limpio.
const FILTRO_POR_TORRE: float = 30.0

# ------------------------------------------------------------ XP (propuesta)
const XP: Dictionary = {
	"nube": 10,
	"nube_grande": 20,
	"emisor": 25,
	"robot_emisor": 20,
	"saboteador": 20,
	"purificador_calle": 20,
	"generador_jefe": 30,
	"torre": 30,
	"nivel": 60,
	"nivel_jefe": 120,
}

# ------------------------------------------------------------ Niveles
const ESCENAS: Dictionary = {
	"3-1": "res://Scenes/Mundo3/nivel_3_1_ciudad_humo.tscn",
	"3-2": "res://Scenes/Mundo3/nivel_3_2_filtros.tscn",
	"3-3": "res://Scenes/Mundo3/nivel_3_3_senor_smog.tscn",
}
const MAPA: String = "res://Scenes/Mundo3/niveles_mundo_3.tscn"

## Desbloqueo PROPUESTO mientras el Mundo 2 no esté integrado:
## 3-1 se abre al completar el Rey Basurón (1-3); cada nivel abre el siguiente.
## Cuando el Mundo 2 esté integrado, 3-1 debería pedir el Tronchador (2-3).
const REQUISITO: Dictionary = {
	"3-1": "1-3",
	"3-2": "3-1",
	"3-3": "3-2",
}


static func nivel_desbloqueado(id: String) -> bool:
	var previo: String = String(REQUISITO.get(id, ""))
	if previo == "":
		return false
	return bool(Progreso.info_nivel(previo).get("completado", false))


static func requisito_texto(id: String) -> String:
	var previo: String = String(REQUISITO.get(id, ""))
	match previo:
		"1-3":
			return "Vence al Rey Basurón (Mundo 1)"
		"3-1":
			return "Completa Ciudad entre humo"
		"3-2":
			return "Completa Filtros bajo ataque"
	return ""


static func id_de_escena(ruta: String) -> String:
	for id in ESCENAS:
		if String(ESCENAS[id]) == ruta:
			return id
	return ""


## Herramientas obtenidas. Limpieza siempre; Purificador al entrar al Mundo 3.
## El Sembrador se considera obtenido solo si el Mundo 2 lo registró en el
## guardado (contrato propuesto: Progreso.datos["herramientas"]).
static func herramientas_obtenidas() -> Array[String]:
	var lista: Array[String] = [LIMPIEZA]
	var guardadas: Array = Progreso.datos.get("herramientas", []) if Progreso.datos is Dictionary else []
	if SEMBRADOR in guardadas:
		lista.append(SEMBRADOR)
	lista.append(PURIFICADOR)
	return lista
