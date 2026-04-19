import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/tarea.dart';
import 'tarea_repository.dart';

class TareaRepoSharedPrefs implements TareaRepository {
  // La clave bajo la que se guarda la lista en SharedPreferences.
  // Usar una constante evita errores tipográficos al leer/escribir.
  static const _claveTareas = 'tareas_lista';

  // La instancia de SharedPreferencesWithCache.
  // Se inicializa en el constructor de fábrica (create).
  final SharedPreferencesWithCache _prefs;

  // Constructor privado: solo se crea desde el método create().
  TareaRepoSharedPrefs._(this._prefs);

  // Constructor de fábrica asíncrono.
  // Devuelve un Future porque SharedPreferencesWithCache
  // necesita inicializarse de forma asíncrona (carga desde disco).
  static Future<TareaRepoSharedPrefs> create() async {
    final prefs = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(
        // allowList restringe qué claves puede gestionar esta instancia.
        // Buena práctica: cada instancia solo gestiona sus propias claves.
        allowList: {_claveTareas},
      ),
    );
    return TareaRepoSharedPrefs._(prefs);
  }

  // ── Métodos privados auxiliares ──────────────────────────────

  // Lee la lista de Strings del caché y la deserializa a List<Tarea>.
  List<Tarea> _leerTareas() {
    final lista = _prefs.getStringList(_claveTareas) ?? [];
    return lista
        .map((jsonStr) => Tarea.fromJson(
        jsonDecode(jsonStr) as Map<String, dynamic>))
        .toList();
  }

  // Serializa la lista de Tareas y la escribe en SharedPreferences.
  Future<void> _guardarTodas(List<Tarea> tareas) async {
    final lista = tareas
        .map((t) => jsonEncode(t.toJson()))
        .toList();
    await _prefs.setStringList(_claveTareas, lista);
  }

  // ── Implementación del contrato ──────────────────────────────
  @override
  Future<List<Tarea>> obtenerTodas() async {
    // La lectura es del caché en RAM — instantánea.
    return _leerTareas();
  }

  @override
  Future<void> guardar(Tarea tarea) async {
    final actuales = _leerTareas();
    actuales.add(tarea);
    await _guardarTodas(actuales);
  }

  @override
  Future<void> actualizar(Tarea tarea) async {
    final actuales = _leerTareas();
    final i = actuales.indexWhere((t) => t.id == tarea.id);
    if (i != -1) {
      actuales[i] = tarea;
      await _guardarTodas(actuales);
    }
  }

  @override
  Future<void> eliminar(String id) async {
    final actuales =
    _leerTareas()..removeWhere((t) => t.id == id);
    await _guardarTodas(actuales);
  }
}