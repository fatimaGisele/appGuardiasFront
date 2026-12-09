import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/models/turno_model.dart';


String _etiquetaEstado(String estado) {
  switch (estado) {
    case 'programado':
      return 'Programado';
    case 'activo':
      return 'Activo';
    case 'completado':
      return 'Completado';
    case 'perdido':
      return 'Perdido';
    default:
      return estado;
  }
}

/// muestra el detalle del turno
void mostrarDetalleTurno(BuildContext context, Turno turno) {
  final formato = DateFormat('dd/MM/yyyy HH:mm');

  Widget fila(String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(etiqueta, style: AppTextStyles.bodySecondary),
          ),
          Expanded(child: Text(valor, style: AppTextStyles.body)),
        ],
      ),
    );
  }

  showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(turno.nombre, style: AppTextStyles.heading3),
            const SizedBox(height: 12),
            fila('Estado', _etiquetaEstado(turno.estado)),
            fila('Inicio', formato.format(turno.fechaInicio)),
            fila('Fin', formato.format(turno.fechaFin)),
            if (turno.usuarioNombre != null && turno.usuarioNombre!.isNotEmpty)
              fila('Guardia', turno.usuarioNombre!),
            if (turno.descripcion != null && turno.descripcion!.isNotEmpty)
              fila('Descripción', turno.descripcion!),
          ],
        ),
      ),
    ),
  );
}
