extends Control

var data: Array = [100, 120, 90, 150, 130]

func set_data(new_data: Array) -> void:
	var data_new: Array[float] = []
	for value in new_data:
		data_new.append(float(value))
	data = data_new
	queue_redraw()


func _draw() -> void:
	if data.size() < 2:
		return

	var padding := 30.0
	var chart_width := size.x - padding * 2
	var chart_height := size.y - padding * 2

	var min_value = data.min()
	var max_value = data.max()

	if min_value == max_value:
		max_value += 1

	# Draw background
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.08, 0.08, 0.08))

	# Draw axes
	var origin := Vector2(padding, size.y - padding)
	var x_axis_end := Vector2(size.x - padding, size.y - padding)
	var y_axis_end := Vector2(padding, padding)

	draw_line(origin, x_axis_end, Color.WHITE, 2.0)
	draw_line(origin, y_axis_end, Color.WHITE, 2.0)

	# Draw line chart
	var points: Array[Vector2] = []

	for i in range(data.size()):
		var x := padding + float(i) / float(data.size() - 1) * chart_width

		var normalized := float(data[i] - min_value) / float(max_value - min_value)
		var y := size.y - padding - normalized * chart_height

		points.append(Vector2(x, y))

	for i in range(points.size() - 1):
		draw_line(points[i], points[i + 1], Color.LIME_GREEN, 3.0)

	# Draw points
	for point in points:
		draw_circle(point, 4.0, Color.YELLOW)
