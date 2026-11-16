#!/usr/bin/env bash
# Creates the Clean Architecture skeleton of a feature (CLAUDE.md, section 6).
#
#   tools/create_feature.sh <app> <feature>
#   tools/create_feature.sh cliente booking
#
# <app> is a folder under apps/; <feature> is snake_case. It creates
# lib/features/<feature>/ with domain, data and presentation, the
# <feature>_di.dart registration and the matching test folders. Then register
# the feature in lib/app/di/injector.dart.
set -euo pipefail

usage() {
  echo "Uso: tools/create_feature.sh <app> <feature>   (ex.: cliente booking)" >&2
  exit 64
}

[[ $# -eq 2 ]] || usage
app="$1"
feature="$2"

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
app_dir="$root/apps/$app"

if [[ ! -f "$app_dir/pubspec.yaml" ]]; then
  echo "App não encontrado: apps/$app" >&2
  exit 1
fi
if [[ ! "$feature" =~ ^[a-z][a-z0-9]*(_[a-z0-9]+)*$ ]]; then
  echo "Nome da feature em snake_case, em inglês (ex.: booking, salon_profile)." >&2
  exit 1
fi

feature_dir="$app_dir/lib/features/$feature"
test_dir="$app_dir/test/features/$feature"
if [[ -e "$feature_dir" ]]; then
  echo "A feature já existe: apps/$app/lib/features/$feature" >&2
  exit 1
fi

package="$(sed -n 's/^name: *//p' "$app_dir/pubspec.yaml" | head -n 1)"
# salon_profile -> SalonProfile
pascal="$(echo "$feature" | awk -F_ '{ for (i = 1; i <= NF; i++) printf "%s", toupper(substr($i, 1, 1)) substr($i, 2) }')"

folders=(
  domain/entities
  domain/repositories
  domain/usecases
  data/datasources
  data/models
  data/mappers
  data/repositories
  presentation/cubit
  presentation/pages
  presentation/widgets
)
for folder in "${folders[@]}"; do
  mkdir -p "$feature_dir/$folder" "$test_dir/$folder"
  touch "$feature_dir/$folder/.gitkeep" "$test_dir/$folder/.gitkeep"
done

cat > "$feature_dir/${feature}_di.dart" <<DART
import 'package:get_it/get_it.dart';

/// Registers the $feature feature: data sources and repositories as lazy
/// singletons, use cases as lazy singletons, Cubits as factories.
void register${pascal}Feature(GetIt getIt) {}
DART

echo "Criado: apps/$app/lib/features/$feature e apps/$app/test/features/$feature"
echo "Próximo passo: em apps/$app/lib/app/di/injector.dart, importe"
echo "  package:$package/features/$feature/${feature}_di.dart"
echo "e chame register${pascal}Feature(locator)."
