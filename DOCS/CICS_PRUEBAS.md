# Prueba de programas CICS

Esta guia cubre la carga y prueba de los programas CICS del sistema de
biblioteca usando Zowe para transferir archivos al mainframe y un emulador
3270 para ejecutar las transacciones.

## Artefactos CICS

Programas COBOL:

- `COBOL.SOURCE/BIBMEN06.cbl`: transaccion `MN06`.
- `COBOL.SOURCE/BIBCON06.cbl`: transaccion `CO06`.
- `COBOL.SOURCE/BIBPRE06.cbl`: transaccion `PR06`.

Mapas BMS:

- `BMS.SOURCE/BIBME06.bms`.
- `BMS.SOURCE/BIBCO06.bms`.
- `BMS.SOURCE/BIBPR06.bms`.

Relacion programa/mapa:

```text
BIBMEN06 usa MAPSET BIBME06 y transaccion MN06.
BIBCON06 usa MAPSET BIBCO06 y transaccion CO06.
BIBPRE06 usa MAPSET BIBPR06 y transaccion PR06.
```

JCL:

- `JCL.SOURCE/CICSMAP.jcl`: compila un mapa BMS.
- `JCL.SOURCE/CICSPGM.jcl`: compila un programa COBOL CICS/DB2.
- `JCL.SOURCE/CICSBIND.jcl`: bind de `BIBMEN06`, `BIBCON06`
  y `BIBPRE06`.

## Prerrequisitos

- Tablas DB2 creadas con `JCL.SOURCE/RUNSQL.jcl`.
- Datos cargados en `KC03G24.USUARIOS` y `KC03G24.LIBROS`.
- PDS existentes:
  - `KC02814.GRUPO6.COBOL.SOURCE`
  - `KC02814.GRUPO6.COBOL.COPYLIB`
  - `KC02814.GRUPO6.BMS.SOURCE`
  - `KC02814.GRUPO6.JCL.SOURCE`
  - `KC02814.GRUPO6.DBRM`
  - `KC02814.GRUPO6.LOAD.LIBRARY`
- Acceso a CICS con las transacciones definidas o permiso para pedir su
  definicion al administrador.

## 1. Subir fuentes con Zowe

Desde la raiz del repo:

```bash
zowe files upload file-to-data-set "BMS.SOURCE/BIBME06.bms" "KC02814.GRUPO6.BMS.SOURCE(BIBME06)"
zowe files upload file-to-data-set "BMS.SOURCE/BIBCO06.bms" "KC02814.GRUPO6.BMS.SOURCE(BIBCO06)"
zowe files upload file-to-data-set "BMS.SOURCE/BIBPR06.bms" "KC02814.GRUPO6.BMS.SOURCE(BIBPR06)"

zowe files upload file-to-data-set "COBOL.SOURCE/BIBMEN06.cbl" "KC02814.GRUPO6.COBOL.SOURCE(BIBMEN06)"
zowe files upload file-to-data-set "COBOL.SOURCE/BIBCON06.cbl" "KC02814.GRUPO6.COBOL.SOURCE(BIBCON06)"
zowe files upload file-to-data-set "COBOL.SOURCE/BIBPRE06.cbl" "KC02814.GRUPO6.COBOL.SOURCE(BIBPRE06)"

zowe files upload file-to-data-set "JCL.SOURCE/CICSMAP.jcl" "KC02814.GRUPO6.JCL.SOURCE(CICSMAP)"
zowe files upload file-to-data-set "JCL.SOURCE/CICSPGM.jcl" "KC02814.GRUPO6.JCL.SOURCE(CICSPGM)"
zowe files upload file-to-data-set "JCL.SOURCE/CICSBIND.jcl" "KC02814.GRUPO6.JCL.SOURCE(CICSBIND)"
```

## 2. Compilar mapas BMS

Editar `KC02814.GRUPO6.JCL.SOURCE(CICSMAP)` y cambiar:

```jcl
//SETMAP   SET MAPA=BIBME06,MAPSET=BIBME06
```

Ejecutar una vez por cada mapa, usando estos pares:

```text
MAPA=BIBME06,MAPSET=BIBME06
MAPA=BIBCO06,MAPSET=BIBCO06
MAPA=BIBPR06,MAPSET=BIBPR06
```

```bash
zowe jobs submit data-set "KC02814.GRUPO6.JCL.SOURCE(CICSMAP)" \
  --wait-for-output
```

El resultado esperado es:

- Load module del mapset en `KC02814.GRUPO6.LOAD.LIBRARY`.
- Copybook COBOL generado en `KC02814.GRUPO6.COBOL.COPYLIB`.

## 3. Compilar programas COBOL CICS

Editar `KC02814.GRUPO6.JCL.SOURCE(CICSPGM)` y cambiar:

```jcl
//SETPROG  SET PROG=BIBMEN06
```

Ejecutar una vez por cada programa: `BIBMEN06`, `BIBCON06`, `BIBPRE06`.

```bash
zowe jobs submit data-set "KC02814.GRUPO6.JCL.SOURCE(CICSPGM)" \
  --wait-for-output
```

Notas:

- Los tres programas usan SQL embebido y generan DBRM.

## 4. Bind DB2

Ejecutar:

```bash
zowe jobs submit data-set "KC02814.GRUPO6.JCL.SOURCE(CICSBIND)" \
  --wait-for-output
```

El JCL bindea los DBRM actuales en `CURSOG06` y `GRUPO6`, porque el entorno
observado usa ambos nombres segun el tipo de ejecucion. Si aparece
`SQLCODE -805`, confirmar que se recompilaron `BIBMEN06`, `BIBCON06` y
`BIBPRE06` antes de ejecutar este bind; el DBRM debe coincidir con el load
module instalado en CICS.

## 5. Definir o refrescar recursos CICS

Si las transacciones no existen, pedir al administrador o ejecutar desde CEDA
con el grupo que corresponda al entorno:

```text
CEDA DEFINE PROGRAM(BIBMEN06) GROUP(GRUPO6) LANGUAGE(COBOL)
CEDA DEFINE PROGRAM(BIBCON06) GROUP(GRUPO6) LANGUAGE(COBOL)
CEDA DEFINE PROGRAM(BIBPRE06) GROUP(GRUPO6) LANGUAGE(COBOL)

CEDA DEFINE MAPSET(BIBME06) GROUP(GRUPO6)
CEDA DEFINE MAPSET(BIBCO06) GROUP(GRUPO6)
CEDA DEFINE MAPSET(BIBPR06) GROUP(GRUPO6)

CEDA DEFINE TRANSACTION(MN06) GROUP(GRUPO6) PROGRAM(BIBMEN06)
CEDA DEFINE TRANSACTION(CO06) GROUP(GRUPO6) PROGRAM(BIBCON06)
CEDA DEFINE TRANSACTION(PR06) GROUP(GRUPO6) PROGRAM(BIBPRE06)

CEDA INSTALL GROUP(GRUPO6)
```

Si ya existian y se recompilo:

```text
CEMT SET PROGRAM(BIBMEN06) NEWCOPY
CEMT SET PROGRAM(BIBCON06) NEWCOPY
CEMT SET PROGRAM(BIBPRE06) NEWCOPY
CEMT SET PROGRAM(BIBMEN06) PHASEIN
CEMT SET PROGRAM(BIBCON06) PHASEIN
CEMT SET PROGRAM(BIBPRE06) PHASEIN

CEMT SET MAPSET(BIBME06) NEWCOPY
CEMT SET MAPSET(BIBCO06) NEWCOPY
CEMT SET MAPSET(BIBPR06) NEWCOPY
```

## 6. Probar desde emulador 3270

Ingresar a la region CICS y escribir:

```text
MN06
```

Pruebas minimas:

1. Menu principal:
   - `1` navega a consulta de libros.
   - `3` navega a prestamos/devoluciones.
   - `2` consulta DB2 y muestra resumen de usuarios.
   - `4` consulta DB2 y muestra resumen de prestamos/libros.
   - `X` o `PF12` sale.

2. Consulta de libros:
   - Buscar por `COD. LIBRO`.
   - Buscar por `TITULO`.
   - Buscar por `AUTOR`.
   - Buscar por `CATEGORIA`.
   - Usar `PF8` para pagina siguiente y `PF7` para anterior.
   - `PF3` vuelve al menu.

3. Prestamo:
   - Operacion `P`.
   - Informar `COD. USUARIO` activo.
   - Informar `COD. LIBRO` activo con stock disponible.
   - Confirmar con `ENTER`.
   - Verificar mensaje `PRESTAMO REGISTRADO CORRECTAMENTE`.
   - Validar en DB2 que se inserto una fila en `KC03G24.PRESTAMOS` y bajo
     `STOCK_DISPONIBLE`.

4. Devolucion:
   - Operacion `D`.
   - Informar `NRO. PRESTAMO`.
   - Confirmar con `ENTER`.
   - Verificar mensaje `DEVOLUCION REGISTRADA CORRECTAMENTE`.
   - Validar que `FECHA_DEVOL`, `ESTADO='D'`, `MULTA` y stock quedaron
     actualizados.

## 7. Diagnostico rapido

- Si aparece `AEI9`, revisar que el programa este en `LOAD.LIBRARY` y definido
  en CICS.
- Si aparece `MAPFAIL`, revisar que la pantalla se haya enviado antes de
  recibir datos o usar `CLEAR` para reiniciar.
- Si aparece SQL `-206`, comparar el SQL embebido contra `RUNSQL.jcl`.
- Si aparece SQL `-818`, recompilar el COBOL y ejecutar `CICSBIND`.
- Para depurar comandos CICS, activar `CEDF`, ejecutar `MN06`, y revisar cada
  `SEND`, `RECEIVE`, `XCTL` y `SYNCPOINT`.
