
# ADR-0002 – Control de concurrencia mediante transacciones PostgreSQL

**Estado:** Aceptado  
**Fecha:** 01/12/2026

## Contexto

En ReservaYA, varios usuarios pueden intentar reservar un mismo espacio deportivo de forma simultánea.

Si las solicitudes no se controlan correctamente, podrían registrarse más reservas que los turnos disponibles, generando inconsistencias en la información.

## Decisión

Utilizar transacciones de PostgreSQL y actualizaciones condicionales para controlar la disponibilidad de los espacios.

La API utiliza una actualización atómica que descuenta un turno únicamente cuando existe disponibilidad:

```sql
UPDATE items
SET cantidad = cantidad - 1
WHERE id = $1 AND cantidad > 0;
```

Si no se actualiza ninguna fila, la API cancela la transacción mediante ROLLBACK y devuelve el código HTTP 409.

Cuando existe disponibilidad, se registra la reserva y se confirma la transacción mediante COMMIT.

Adicionalmente, la base de datos utiliza una restricción CHECK que impide almacenar cantidades negativas.

## Alternativas descartadas

- Validar la disponibilidad únicamente desde el frontend: no garantiza la consistencia cuando varios usuarios reservan simultáneamente.
- Consultar y actualizar la disponibilidad mediante operaciones independientes sin protección transaccional: puede generar condiciones de carrera.
- Utilizar bloqueos distribuidos mediante Redis: incorpora infraestructura y complejidad adicionales que no se justifican para el escenario académico.

## Criterio de decisión

- RNF-03: cero reservas excedentes y cero valores negativos de disponibilidad ante 20 solicitudes simultáneas sobre un espacio con un único turno.
- RNF-05: mantener el costo de infraestructura dentro del presupuesto establecido.

## Consecuencias

Se protege la integridad de los datos y se reduce el riesgo de aceptar reservas por encima de la disponibilidad existente.

Las operaciones concurrentes sobre un mismo espacio pueden generar tiempos de espera debido a los bloqueos internos de PostgreSQL.

El mecanismo actual controla cantidades de turnos disponibles, pero no garantiza la exclusividad de franjas horarias específicas.

## Reversión

Se reconsiderará el mecanismo si el sistema requiere reservas por fecha y hora específicas o si las pruebas de concurrencia evidencian problemas de rendimiento que impidan cumplir los RNF.

En ese caso, se evaluarán restricciones de unicidad por espacio y franja horaria, junto con mecanismos adicionales de concurrencia.
