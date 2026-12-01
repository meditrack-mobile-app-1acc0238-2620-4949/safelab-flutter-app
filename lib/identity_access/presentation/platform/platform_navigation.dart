import 'package:flutter/material.dart';

import '../../../shared/domain/workspace.dart';

/// Destinations of the bottom bar of the platform console.
enum PlatformTab {
  overview('Overview', 'Resumen', Icons.dashboard_outlined),
  companies('Organizations', 'Empresas', Icons.apartment_rounded),
  activity('Activity & audit', 'Actividad', Icons.history_rounded),
  more('More', 'Más', Icons.apps_rounded);

  const PlatformTab(this.en, this.es, this.icon);
  final String en;
  final String es;
  final IconData icon;
}

/// Screens opened from the More tab of the console.
enum PlatformSection {
  users('Global users', 'Usuarios globales'),
  subscriptions('Subscriptions', 'Suscripciones'),
  settings('Settings', 'Configuración');

  const PlatformSection(this.en, this.es);
  final String en;
  final String es;
}

/// Parts of the detail of a company.
enum CompanyTab {
  general('General', 'General'),
  users('Users', 'Usuarios'),
  devices('Devices', 'Dispositivos'),
  billing('Billing', 'Pagos'),
  operations('Operations', 'Operaciones');

  const CompanyTab(this.en, this.es);
  final String en;
  final String es;
}

/// A screen of the console opened above one of its tabs.
sealed class PlatformRoute {
  const PlatformRoute();
}

final class SectionRoute extends PlatformRoute {
  const SectionRoute(this.section);
  final PlatformSection section;
}

final class CompanyRoute extends PlatformRoute {
  const CompanyRoute(this.organizationId, {this.tab = CompanyTab.general});
  final String organizationId;

  /// The part shown first.
  final CompanyTab tab;
}

/// Every record of a collection, of one company or of all of them.
final class ListRoute extends PlatformRoute {
  const ListRoute(this.collection, {this.organizationId});
  final RecordCollection collection;
  final String? organizationId;
}
