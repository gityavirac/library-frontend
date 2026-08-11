/// Categorías y subcategorías fijas.
///
/// El backend no expone una tabla de subcategorías, así que se mantienen
/// hardcodeadas igual que en `frontend` (add_book_screen.dart).
const Map<String, List<String>> kCategories = {
  'Desarrollo de Software': ['Frontend', 'Backend', 'Móvil', 'Base de Datos'],
  'Marketing': ['Digital', 'Tradicional', 'Redes Sociales', 'SEO'],
  'Guía Nacional de Turismo': ['Destinos', 'Hoteles', 'Restaurantes', 'Actividades'],
  'Arte Culinario': ['Cocina Nacional', 'Cocina Internacional', 'Repostería', 'Bebidas'],
  'Idiomas': ['Inglés', 'Francés', 'Alemán', 'Portugués'],
  'Diseño de Modas': ['General'],
  'Investigacion Yavirac': ['General'],
  'Libros Físicos': ['General'],
  'Repositorio de los trabajos de titulación': ['General'],
};

/// Devuelve el mapa de categorías con el mismo formato que el backend:
/// `[{ name, subcategories: [{ name, is_active }] }]`.
List<Map<String, dynamic>> categoriesWithSubs() {
  return kCategories.entries.map((e) => {
        'name': e.key,
        'subcategories': e.value
            .map((s) => {'name': s, 'is_active': true})
            .toList(),
      }).toList();
}
