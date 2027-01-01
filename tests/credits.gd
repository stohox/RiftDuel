extends SceneTree

func _initialize():
	var credits := FileAccess.open("res://dist/Godot-LICENSE.txt",FileAccess.WRITE)
	credits.store_line(Engine.get_license_text())
	for part in Engine.get_copyright_info():
		credits.store_line(part.name)
		for section in part.parts:
			credits.store_line("\n".join(section.copyright))
			credits.store_line(section.license+"\n")
	for item in Engine.get_license_info():
		credits.store_line(item)
		credits.store_line(Engine.get_license_info()[item])
	credits.close()
	quit()
