class_name CatalogoResiduos
extends RefCounted
## Datos de los residuos y de los compartimientos de la estación de reciclaje.
## GDD 5.5: plástico, papel y cartón, orgánicos, metal y vidrio.
## Cada categoría tiene color, forma e icono para no depender solo del color.

const CATEGORIAS: Dictionary = {
	"plastico": {
		"nombre": "Plástico",
		"color": Color(0.98, 0.80, 0.12),
		"forma": "triangulo",
		"consejo": "Botellas y bolsas de plástico se reciclan si están limpias y vacías.",
	},
	"papel": {
		"nombre": "Papel y cartón",
		"color": Color(0.20, 0.50, 0.95),
		"forma": "cuadrado",
		"consejo": "El papel y el cartón secos se convierten en papel nuevo.",
	},
	"organico": {
		"nombre": "Orgánicos",
		"color": Color(0.55, 0.36, 0.18),
		"forma": "circulo",
		"consejo": "Los restos de comida se transforman en abono para las plantas.",
	},
	"metal": {
		"nombre": "Metal",
		"color": Color(0.62, 0.65, 0.70),
		"forma": "hexagono",
		"consejo": "Las latas de metal pueden fundirse y reutilizarse muchas veces.",
	},
	"vidrio": {
		"nombre": "Vidrio",
		"color": Color(0.20, 0.72, 0.38),
		"forma": "rombo",
		"consejo": "El vidrio se recicla sin perder calidad. ¡Cuidado, no lo rompas!",
	},
}

## Orden fijo de los compartimientos en la estación.
const ORDEN: Array[String] = ["plastico", "papel", "organico", "metal", "vidrio"]

const RESIDUOS: Dictionary = {
	"botella_plastico": {"nombre": "Botella de plástico", "categoria": "plastico"},
	"bolsa_plastico": {"nombre": "Bolsa de plástico", "categoria": "plastico"},
	"caja_carton": {"nombre": "Caja de cartón", "categoria": "papel"},
	"periodico": {"nombre": "Periódico", "categoria": "papel"},
	"cascara_banana": {"nombre": "Cáscara de banana", "categoria": "organico"},
	"resto_manzana": {"nombre": "Resto de manzana", "categoria": "organico"},
	"lata": {"nombre": "Lata de aluminio", "categoria": "metal"},
	"tapa_metal": {"nombre": "Tapa de metal", "categoria": "metal"},
	"botella_vidrio": {"nombre": "Botella de vidrio", "categoria": "vidrio"},
	"frasco_vidrio": {"nombre": "Frasco de vidrio", "categoria": "vidrio"},
}


static func categoria_de(tipo: String) -> String:
	return String(RESIDUOS.get(tipo, {}).get("categoria", "plastico"))


static func nombre_de(tipo: String) -> String:
	return String(RESIDUOS.get(tipo, {}).get("nombre", tipo))


static func color_de(tipo: String) -> Color:
	return CATEGORIAS[categoria_de(tipo)]["color"]


static func forma_de(tipo: String) -> String:
	return CATEGORIAS[categoria_de(tipo)]["forma"]
