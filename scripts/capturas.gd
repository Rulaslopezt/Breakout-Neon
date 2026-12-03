extends Node
## Capturador de pantallas para el kit de publicación (solo build de depuración).
##
## Pulsa **F12** mientras juegas para guardar un PNG de lo que se ve en pantalla:
## menú, partida, HUD, pausa, fin de partida… sirve para las capturas de la
## página de itch.io.
##
## Los archivos van a `res://capturas/` cuando el juego se ejecuta desde el editor
## (es la carpeta más cómoda de encontrar). Si esa carpeta no se puede escribir,
## se guarda en `user://capturas/`. La carpeta `res://capturas/` lleva un
## `.gdignore` para que Godot no intente importar ni exportar las capturas.

const CARPETA_RES: String = "res://capturas"
const CARPETA_USUARIO: String = "user://capturas"


func _unhandled_input(evento: InputEvent) -> void:
	# Solo en ejecución de depuración: en la versión publicada no hace nada.
	if not OS.is_debug_build():
		return
	if evento is InputEventKey and evento.pressed and not evento.echo:
		if evento.keycode == KEY_F12:
			_capturar()


## Guarda un PNG del fotograma actual. Es una corrutina: espera a que el
## fotograma esté dibujado para poder leer la textura del viewport.
func _capturar() -> void:
	await RenderingServer.frame_post_draw
	var imagen: Image = get_viewport().get_texture().get_image()
	if imagen == null:
		push_warning("Captura: no se pudo leer el viewport.")
		return

	var marca: String = Time.get_datetime_string_from_system().replace(":", "-").replace("T", "_")
	var carpeta: String = _carpeta_destino()
	var ruta: String = "%s/captura_%s.png" % [carpeta, marca]

	var error: int = imagen.save_png(ruta)
	if error != OK and carpeta != CARPETA_USUARIO:
		# Si res:// es de solo lectura (versión exportada), se reintenta en user://.
		DirAccess.make_dir_recursive_absolute(CARPETA_USUARIO)
		ruta = "%s/captura_%s.png" % [CARPETA_USUARIO, marca]
		error = imagen.save_png(ruta)

	if error == OK:
		print("[CAPTURA] guardada en: %s" % ProjectSettings.globalize_path(ruta))
	else:
		push_warning("Captura: no se pudo guardar el PNG (error %d)." % error)


## Devuelve la carpeta donde se puede escribir (res:// si hay editor abierto,
## user:// como respaldo).
func _carpeta_destino() -> String:
	if _escribible(CARPETA_RES):
		return CARPETA_RES
	DirAccess.make_dir_recursive_absolute(CARPETA_USUARIO)
	return CARPETA_USUARIO


func _escribible(carpeta: String) -> bool:
	DirAccess.make_dir_recursive_absolute(carpeta)
	var prueba: FileAccess = FileAccess.open(carpeta + "/.prueba_escritura", FileAccess.WRITE)
	if prueba == null:
		return false
	prueba.close()
	DirAccess.remove_absolute(carpeta + "/.prueba_escritura")
	return true
