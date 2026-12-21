class_name CalculatorDoc
extends Document
## Calculadora: suma los puntos del examen con las correcciones del profesor
## y calcula la nota final con las prácticas.

var _exam_doc: ExamDoc
var _practice: float = 0.0
var _params: Dictionary = {}
var _sum_label: Label
var _final_label: Label


func _init() -> void:
	super(UiKit.translate("CALCULADORA"), 104, Color("#8e9296"))
	_sum_label = add_line(UiKit.translate("Suma:  --"), UiKit.INK, &"type", 16)
	_final_label = add_line("Final: --", UiKit.INK, &"type", 16)
	var b := UiKit.button(UiKit.translate("CALCULAR"), _calculate)
	body.add_child(b)


func bind_case(exam_doc: ExamDoc, practice: float, params: Dictionary) -> void:
	_exam_doc = exam_doc
	_practice = practice
	_params = params
	_sum_label.text = UiKit.translate("Suma:  --")
	_final_label.text = "Final: --"
	_exam_doc.changed.connect(_calculate)


func _calculate() -> void:
	if _exam_doc == null:
		return
	var exam_points: float = _exam_doc.player_sum()
	var final_grade: float = RuleValidator.final_grade_of(exam_points, _practice, _params)
	_sum_label.text = UiKit.translate("Suma:  %s") % UiKit.num(exam_points, 2)
	_final_label.text = "Final: %s" % UiKit.num(final_grade, 2)
