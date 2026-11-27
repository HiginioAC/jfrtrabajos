import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/modelos.dart';
import '../ui/comunes/arranque_page.dart';
import '../ui/comunes/avisos_celular_page.dart';
import '../ui/comunes/avisos_page.dart';
import '../ui/comunes/iniciar_sesion_page.dart';
import '../ui/comunes/marco_navegacion.dart';
import '../ui/comunes/registro_datos_page.dart';
import '../ui/comunes/registro_rol_page.dart';
import '../ui/empleador/cuenta_page.dart';
import '../ui/empleador/cuenta_revision_page.dart';
import '../ui/empleador/en_curso_page.dart';
import '../ui/empleador/mis_vacantes_page.dart';
import '../ui/empleador/nueva_vacante_page.dart';
import '../ui/empleador/postulantes_page.dart';
import '../ui/trabajador/detalle_vacante_page.dart';
import '../ui/trabajador/inicio_page.dart';
import '../ui/trabajador/perfil_page.dart';
import '../ui/trabajador/postulaciones_page.dart';

/// Rutas de la app.
abstract final class Rutas {
  static const arranque = '/arranque';
  static const entrar = '/entrar';
  static const registro = '/registro';
  static const registroDatos = '/registro/datos';

  // Trabajador
  static const tInicio = '/t/inicio';
  static String tVacante(String id) => '/t/inicio/vacante/$id';
  static const tPostulaciones = '/t/postulaciones';
  static const tAvisos = '/t/avisos';
  static const tAvisosCelular = '/t/avisos/celular';
  static const tPerfil = '/t/perfil';

  // Empleador
  static const eRevision = '/e/revision';
  static const eVacantes = '/e/vacantes';
  static const eNuevaVacante = '/e/vacantes/nueva';
  static const ePostulantes = '/e/postulantes';
  static const eEnCurso = '/e/en-curso';
  static const eCuenta = '/e/cuenta';
  static const eAvisos = '/e/avisos';
  static const eAvisosCelular = '/e/avisos/celular';
}

final _raiz = GlobalKey<NavigatorState>(debugLabel: 'raiz');

final router = GoRouter(
  navigatorKey: _raiz,
  initialLocation: Rutas.arranque,
  routes: [
    GoRoute(
      path: Rutas.arranque,
      builder: (context, state) => const ArranquePage(),
    ),
    GoRoute(
      path: Rutas.entrar,
      builder: (context, state) => const IniciarSesionPage(),
    ),
    GoRoute(
      path: Rutas.registro,
      builder: (context, state) => const RegistroRolPage(),
      routes: [
        GoRoute(
          path: 'datos',
          builder: (context, state) => RegistroDatosPage(
            rol: state.uri.queryParameters['rol'] == 'empleador'
                ? Rol.empleador
                : Rol.trabajador,
          ),
        ),
      ],
    ),

    // ------------------------------------------------------- Trabajador
    StatefulShellRoute(
      builder: (context, state, shell) => MarcoNavegacion(
        shell: shell,
        destinos: const [
          Destino(Icons.home_outlined, Icons.home_rounded, 'Inicio'),
          Destino(
            Icons.assignment_outlined,
            Icons.assignment_rounded,
            'Postulaciones',
          ),
          Destino(
            Icons.notifications_outlined,
            Icons.notifications_rounded,
            'Avisos',
            conInsignia: true,
          ),
          Destino(Icons.person_outline_rounded, Icons.person_rounded, 'Perfil'),
        ],
      ),
      navigatorContainerBuilder: (context, shell, hijos) =>
          RamasConFundido(indice: shell.currentIndex, hijos: hijos),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Rutas.tInicio,
              builder: (context, state) => const InicioPage(),
              routes: [
                GoRoute(
                  path: 'vacante/:id',
                  parentNavigatorKey: _raiz,
                  builder: (context, state) => DetalleVacantePage(
                    vacanteId: state.pathParameters['id']!,
                  ),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Rutas.tPostulaciones,
              builder: (context, state) => const PostulacionesPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Rutas.tAvisos,
              builder: (context, state) => const AvisosPage(),
              routes: [
                GoRoute(
                  path: 'celular',
                  parentNavigatorKey: _raiz,
                  builder: (context, state) => const AvisosCelularPage(),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Rutas.tPerfil,
              builder: (context, state) => const PerfilPage(),
            ),
          ],
        ),
      ],
    ),

    // -------------------------------------------------------- Empleador
    GoRoute(
      path: Rutas.eRevision,
      builder: (context, state) => const CuentaRevisionPage(),
    ),
    GoRoute(
      path: Rutas.eAvisos,
      builder: (context, state) => const AvisosPage(),
      routes: [
        GoRoute(
          path: 'celular',
          builder: (context, state) => const AvisosCelularPage(),
        ),
      ],
    ),
    StatefulShellRoute(
      builder: (context, state, shell) => MarcoNavegacion(
        shell: shell,
        destinos: const [
          Destino(Icons.work_outline_rounded, Icons.work_rounded, 'Vacantes'),
          Destino(
            Icons.people_outline_rounded,
            Icons.people_rounded,
            'Postulantes',
          ),
          Destino(
            Icons.construction_outlined,
            Icons.construction_rounded,
            'En curso',
          ),
          Destino(
            Icons.storefront_outlined,
            Icons.storefront_rounded,
            'Cuenta',
          ),
        ],
      ),
      navigatorContainerBuilder: (context, shell, hijos) =>
          RamasConFundido(indice: shell.currentIndex, hijos: hijos),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Rutas.eVacantes,
              builder: (context, state) => const MisVacantesPage(),
              routes: [
                GoRoute(
                  path: 'nueva',
                  parentNavigatorKey: _raiz,
                  builder: (context, state) => const NuevaVacantePage(),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Rutas.ePostulantes,
              builder: (context, state) => const PostulantesPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Rutas.eEnCurso,
              builder: (context, state) => const EnCursoPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Rutas.eCuenta,
              builder: (context, state) => const CuentaPage(),
            ),
          ],
        ),
      ],
    ),
  ],
);
