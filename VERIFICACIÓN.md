# Verificación

| Funcionalidad | Escenario | Cómo lo probé | Resultado | Evidencia |
|---|---|---|---|---|
| Roles | 1.1 Entrar con un rol | En el celular, abrí la app y entré como andinista y como rescatista. | cumple | evidencias/01-1.1-entrar-con-rol.jpeg |
| Roles | 1.2 Salir del rol | En el celular, pulsé “Salir” desde cada rol y comprobé el regreso al inicio. | cumple |  |
| Detección de caídas | 2.1 Lectura del sensor | En el celular, comprobé la lectura con sensor real y simulador. | cumple | evidencias/02-2.1-lectura-sensor-real.jpeg<br>evidencias/03-2.1-lectura-sensor-simulada.jpeg |
| Detección de caídas | 2.2 Posible caída | En el celular, activé el simulador y pulsé “Simular caída”; comprobé el conteo regresivo. | cumple | evidencias/04-2.2-dialogo-posible-caida.jpeg |
| Detección de caídas | 2.3 El andinista está bien | Con el simulador del celular, inicié una caída y pulsé “Estoy bien”; comprobé que se cancelara la alerta. | cumple | evidencias/05-2.3-andinista-esta-bien.jpeg |
| Detección de caídas | 2.4 Sin respuesta | Con el simulador del celular, inicié una caída y dejé terminar el conteo; comprobé el aviso de alerta. | cumple | evidencias/06-2.4-alerta-sin-respuesta.jpeg |
| Ubicación | 3.1 Seguimiento | En el celular con ubicación permitida, comprobé que la posición del andinista apareciera y se actualizara en el mapa del rescatista. | cumple | evidencias/07-3.1-seguimiento-mapa.jpeg |
| Ubicación | 3.2 Permiso negado | En el celular, denegué el permiso de ubicación y comprobé el mensaje explicativo y que la app siguiera abierta. | cumple |  |
| Clima | 4.1 Consulta del clima | En el celular con conexión y posición disponible, comprobé temperatura y viento; también pulsé “Actualizar”. | cumple | evidencias/08-4.1-consulta-clima.jpeg |
| Clima | 4.2 Falla de API | En el celular, interrumpí la conexión para comprobar el mensaje de error y la opción “Reintentar”. | cumple |  |
| Chat | 5.1 Mensajes en tiempo real | En el celular, envié un mensaje desde un rol y comprobé que apareciera en el chat del otro rol. | cumple | evidencias/09-5.1-chat-tiempo-real.jpeg |
| Chat | 5.2 Historial y mensajes del sistema | En el celular, comprobé el historial al abrir el chat y la visualización diferenciada de los mensajes del sistema. | cumple | evidencias/10-5.2-historial-mensajes-sistema.jpeg |

**Reglas de llenado:** En “Cómo lo probé”, indica si usaste sensor real, simulador o emulador y qué hiciste. En “Resultado”, escribe solo “cumple” o “no cumple”; añade una nota corta si hace falta.

No se encontraron capturas identificables para 1.2, 3.2 y 4.2; esas evidencias quedan pendientes.
