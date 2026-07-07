      ***************************************************************
      * PROGRAMA: BIBMEN06 - MENU PRINCIPAL CICS/DB2              *
      * TRANSID : MN06                                            *
      * FUNCION : NAVEGA Y MUESTRA RESUMENES DE LA BASE DB2       *
      ***************************************************************
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BIBMEN06.
       AUTHOR. ESTUDIANTE KC03G24.
       DATE-WRITTEN. 30/06/2026.
       DATE-COMPILED.
      *
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *
           EXEC SQL
               INCLUDE SQLCA
           END-EXEC.
      *
           EXEC SQL BEGIN DECLARE SECTION END-EXEC.
      *
       01 HV-MENU.
           05 HV-EST-ACTIVO           PIC X(1).
           05 HV-EST-INACTIVO         PIC X(1).
           05 HV-EST-PENDIENTE        PIC X(1).
           05 HV-EST-DEVUELTO         PIC X(1).
           05 HV-EST-VENCIDO          PIC X(1).
           05 HV-TIPO-EST             PIC X(1).
           05 HV-TIPO-DOC             PIC X(1).
           05 HV-TIPO-ADM             PIC X(1).
           05 HV-USU-TOTAL            PIC S9(9) COMP.
           05 HV-USU-ACTIVOS          PIC S9(9) COMP.
           05 HV-USU-INACTIVOS        PIC S9(9) COMP.
           05 HV-USU-EST              PIC S9(9) COMP.
           05 HV-USU-DOC              PIC S9(9) COMP.
           05 HV-USU-ADM              PIC S9(9) COMP.
           05 HV-PRE-TOTAL            PIC S9(9) COMP.
           05 HV-PRE-PEND             PIC S9(9) COMP.
           05 HV-PRE-DEV              PIC S9(9) COMP.
           05 HV-PRE-VEN              PIC S9(9) COMP.
           05 HV-LIB-ACTIVOS          PIC S9(9) COMP.
      *
           EXEC SQL END DECLARE SECTION END-EXEC.
      *
       01 WS-COMMAREA.
           05 CA-PROGRAMA             PIC X(8) VALUE SPACES.
           05 FILLER                  PIC X(192) VALUE SPACES.
      *
       01 WS-CONSTANTES.
           05 WS-MAPSET               PIC X(8) VALUE 'BIBME06'.
           05 WS-MAPA                 PIC X(8) VALUE 'BIBME06'.
      *
       01 WS-CONTROL.
           05 WS-SQLCODE              PIC S9(9) COMP VALUE ZERO.
              88 SQL-OK               VALUE 0.
           05 WS-SQLCODE-DISPLAY      PIC -ZZZZZZZZ9.
           05 WS-MSG-MENU             PIC X(79) VALUE SPACES.
      *
       01 WS-DISPLAY.
           05 WS-USU-TOTAL-DISP       PIC ZZZZ9.
           05 WS-USU-ACT-DISP         PIC ZZZZ9.
           05 WS-USU-INA-DISP         PIC ZZZZ9.
           05 WS-USU-EST-DISP         PIC ZZZZ9.
           05 WS-USU-DOC-DISP         PIC ZZZZ9.
           05 WS-USU-ADM-DISP         PIC ZZZZ9.
           05 WS-PRE-TOTAL-DISP       PIC ZZZZ9.
           05 WS-PRE-PEND-DISP        PIC ZZZZ9.
           05 WS-PRE-DEV-DISP         PIC ZZZZ9.
           05 WS-PRE-VEN-DISP         PIC ZZZZ9.
           05 WS-LIB-ACT-DISP         PIC ZZZZ9.
      *
           COPY DFHAID.
           COPY BIBME06.
      *
       LINKAGE SECTION.
       01 DFHCOMMAREA                 PIC X(200).
      *
       PROCEDURE DIVISION.
      *
       MAIN-PROGRAM.
           EXEC CICS HANDLE CONDITION
                MAPFAIL(PRIMERA-VEZ)
           END-EXEC
           IF EIBCALEN > ZERO
               MOVE DFHCOMMAREA TO WS-COMMAREA
           END-IF
           EVALUATE TRUE
               WHEN EIBCALEN = ZERO
                   PERFORM PRIMERA-VEZ
               WHEN EIBAID = DFHPF3
                   PERFORM SALIR
               WHEN EIBAID = DFHPF12
                   PERFORM SALIR
               WHEN EIBAID = DFHCLEAR
                   PERFORM PRIMERA-VEZ
               WHEN OTHER
                   PERFORM PROCESAR-MENU
           END-EVALUATE.
      *
       PRIMERA-VEZ.
           MOVE 'BIBMEN06' TO CA-PROGRAMA
           MOVE LOW-VALUES TO BIBME06O
           MOVE '06' TO GRPNUMO
           MOVE 'SELECCIONE UNA OPCION Y PRESIONE ENTER'
               TO MENSAJEO
           PERFORM ENVIAR-MAPA
           PERFORM RETORNAR.
      *
       PROCESAR-MENU.
           EXEC CICS RECEIVE MAP(WS-MAPA)
                MAPSET(WS-MAPSET)
                INTO(BIBME06I)
           END-EXEC
           PERFORM NORMALIZAR-ENTRADA
           MOVE 'BIBMEN06' TO CA-PROGRAMA
           EVALUATE OPCIONI
               WHEN '1'
                   MOVE SPACES TO WS-COMMAREA
                   EXEC CICS XCTL PROGRAM('BIBCON06')
                        COMMAREA(WS-COMMAREA)
                        LENGTH(LENGTH OF WS-COMMAREA)
                   END-EXEC
               WHEN '2'
                   PERFORM PREPARAR-MAPA
                   PERFORM CONSULTAR-USUARIOS
                   MOVE WS-MSG-MENU TO MENSAJEO
                   PERFORM ENVIAR-MAPA
                   PERFORM RETORNAR
               WHEN '3'
                   MOVE SPACES TO WS-COMMAREA
                   EXEC CICS XCTL PROGRAM('BIBPRE06')
                        COMMAREA(WS-COMMAREA)
                        LENGTH(LENGTH OF WS-COMMAREA)
                   END-EXEC
               WHEN '4'
                   PERFORM PREPARAR-MAPA
                   PERFORM CONSULTAR-REPORTES
                   MOVE WS-MSG-MENU TO MENSAJEO
                   PERFORM ENVIAR-MAPA
                   PERFORM RETORNAR
               WHEN 'X'
                   PERFORM SALIR
               WHEN OTHER
                   MOVE LOW-VALUES TO BIBME06O
                   MOVE '06' TO GRPNUMO
                   MOVE 'OPCION NO VALIDA' TO MENSAJEO
                   PERFORM ENVIAR-MAPA
                   PERFORM RETORNAR
           END-EVALUATE.
      *
       NORMALIZAR-ENTRADA.
           IF OPCIONI = LOW-VALUES
               MOVE SPACE TO OPCIONI
           END-IF
           MOVE FUNCTION UPPER-CASE(OPCIONI) TO OPCIONI.
      *
       PREPARAR-MAPA.
           MOVE LOW-VALUES TO BIBME06O
           MOVE '06' TO GRPNUMO.
      *
       INICIALIZAR-HOST-VARS.
           MOVE 'A' TO HV-EST-ACTIVO
           MOVE 'I' TO HV-EST-INACTIVO
           MOVE 'P' TO HV-EST-PENDIENTE
           MOVE 'D' TO HV-EST-DEVUELTO
           MOVE 'V' TO HV-EST-VENCIDO
           MOVE 'E' TO HV-TIPO-EST
           MOVE 'D' TO HV-TIPO-DOC
           MOVE 'A' TO HV-TIPO-ADM
           MOVE ZERO TO HV-USU-TOTAL HV-USU-ACTIVOS
                        HV-USU-INACTIVOS HV-USU-EST
                        HV-USU-DOC HV-USU-ADM
                        HV-PRE-TOTAL HV-PRE-PEND
                        HV-PRE-DEV HV-PRE-VEN
                        HV-LIB-ACTIVOS
           MOVE SPACES TO WS-MSG-MENU.
      *
       CONSULTAR-USUARIOS.
           PERFORM INICIALIZAR-HOST-VARS
           EXEC SQL
               SELECT COUNT(*)
                 INTO :HV-USU-TOTAL
                 FROM KC03G24.USUARIOS
           END-EXEC
           PERFORM GUARDAR-SQLCODE
           IF NOT SQL-OK
               PERFORM MENSAJE-ERROR-SQL
               EXIT PARAGRAPH
           END-IF
           EXEC SQL
               SELECT COUNT(*)
                 INTO :HV-USU-ACTIVOS
                 FROM KC03G24.USUARIOS
                WHERE ESTADO = :HV-EST-ACTIVO
           END-EXEC
           PERFORM GUARDAR-SQLCODE
           IF NOT SQL-OK
               PERFORM MENSAJE-ERROR-SQL
               EXIT PARAGRAPH
           END-IF
           EXEC SQL
               SELECT COUNT(*)
                 INTO :HV-USU-INACTIVOS
                 FROM KC03G24.USUARIOS
                WHERE ESTADO = :HV-EST-INACTIVO
           END-EXEC
           PERFORM GUARDAR-SQLCODE
           IF NOT SQL-OK
               PERFORM MENSAJE-ERROR-SQL
               EXIT PARAGRAPH
           END-IF
           EXEC SQL
               SELECT COUNT(*)
                 INTO :HV-USU-EST
                 FROM KC03G24.USUARIOS
                WHERE TIPO_USUARIO = :HV-TIPO-EST
                  AND ESTADO = :HV-EST-ACTIVO
           END-EXEC
           PERFORM GUARDAR-SQLCODE
           IF NOT SQL-OK
               PERFORM MENSAJE-ERROR-SQL
               EXIT PARAGRAPH
           END-IF
           EXEC SQL
               SELECT COUNT(*)
                 INTO :HV-USU-DOC
                 FROM KC03G24.USUARIOS
                WHERE TIPO_USUARIO = :HV-TIPO-DOC
                  AND ESTADO = :HV-EST-ACTIVO
           END-EXEC
           PERFORM GUARDAR-SQLCODE
           IF NOT SQL-OK
               PERFORM MENSAJE-ERROR-SQL
               EXIT PARAGRAPH
           END-IF
           EXEC SQL
               SELECT COUNT(*)
                 INTO :HV-USU-ADM
                 FROM KC03G24.USUARIOS
                WHERE TIPO_USUARIO = :HV-TIPO-ADM
                  AND ESTADO = :HV-EST-ACTIVO
           END-EXEC
           PERFORM GUARDAR-SQLCODE
           IF NOT SQL-OK
               PERFORM MENSAJE-ERROR-SQL
               EXIT PARAGRAPH
           END-IF
           MOVE HV-USU-TOTAL     TO WS-USU-TOTAL-DISP
           MOVE HV-USU-ACTIVOS   TO WS-USU-ACT-DISP
           MOVE HV-USU-INACTIVOS TO WS-USU-INA-DISP
           MOVE HV-USU-EST       TO WS-USU-EST-DISP
           MOVE HV-USU-DOC       TO WS-USU-DOC-DISP
           MOVE HV-USU-ADM       TO WS-USU-ADM-DISP
           STRING 'USU TOT:' WS-USU-TOTAL-DISP
                  ' ACT:' WS-USU-ACT-DISP
                  ' INA:' WS-USU-INA-DISP
                  ' EST:' WS-USU-EST-DISP
                  ' DOC:' WS-USU-DOC-DISP
                  ' ADM:' WS-USU-ADM-DISP
               DELIMITED BY SIZE
               INTO WS-MSG-MENU
           END-STRING.
      *
       CONSULTAR-REPORTES.
           PERFORM INICIALIZAR-HOST-VARS
           EXEC SQL
               SELECT COUNT(*)
                 INTO :HV-PRE-TOTAL
                 FROM KC03G24.PRESTAMOS
           END-EXEC
           PERFORM GUARDAR-SQLCODE
           IF NOT SQL-OK
               PERFORM MENSAJE-ERROR-SQL
               EXIT PARAGRAPH
           END-IF
           EXEC SQL
               SELECT COUNT(*)
                 INTO :HV-PRE-PEND
                 FROM KC03G24.PRESTAMOS
                WHERE ESTADO = :HV-EST-PENDIENTE
           END-EXEC
           PERFORM GUARDAR-SQLCODE
           IF NOT SQL-OK
               PERFORM MENSAJE-ERROR-SQL
               EXIT PARAGRAPH
           END-IF
           EXEC SQL
               SELECT COUNT(*)
                 INTO :HV-PRE-DEV
                 FROM KC03G24.PRESTAMOS
                WHERE ESTADO = :HV-EST-DEVUELTO
           END-EXEC
           PERFORM GUARDAR-SQLCODE
           IF NOT SQL-OK
               PERFORM MENSAJE-ERROR-SQL
               EXIT PARAGRAPH
           END-IF
           EXEC SQL
               SELECT COUNT(*)
                 INTO :HV-PRE-VEN
                 FROM KC03G24.PRESTAMOS
                WHERE ESTADO = :HV-EST-VENCIDO
           END-EXEC
           PERFORM GUARDAR-SQLCODE
           IF NOT SQL-OK
               PERFORM MENSAJE-ERROR-SQL
               EXIT PARAGRAPH
           END-IF
           EXEC SQL
               SELECT COUNT(*)
                 INTO :HV-LIB-ACTIVOS
                 FROM KC03G24.LIBROS
                WHERE ESTADO = :HV-EST-ACTIVO
           END-EXEC
           PERFORM GUARDAR-SQLCODE
           IF NOT SQL-OK
               PERFORM MENSAJE-ERROR-SQL
               EXIT PARAGRAPH
           END-IF
           MOVE HV-PRE-TOTAL   TO WS-PRE-TOTAL-DISP
           MOVE HV-PRE-PEND    TO WS-PRE-PEND-DISP
           MOVE HV-PRE-DEV     TO WS-PRE-DEV-DISP
           MOVE HV-PRE-VEN     TO WS-PRE-VEN-DISP
           MOVE HV-LIB-ACTIVOS TO WS-LIB-ACT-DISP
           STRING 'REP PRE TOT:' WS-PRE-TOTAL-DISP
                  ' PEN:' WS-PRE-PEND-DISP
                  ' DEV:' WS-PRE-DEV-DISP
                  ' VEN:' WS-PRE-VEN-DISP
                  ' LIB ACT:' WS-LIB-ACT-DISP
               DELIMITED BY SIZE
               INTO WS-MSG-MENU
           END-STRING.
      *
       GUARDAR-SQLCODE.
           MOVE SQLCODE TO WS-SQLCODE.
      *
       MENSAJE-ERROR-SQL.
           MOVE WS-SQLCODE TO WS-SQLCODE-DISPLAY
           STRING 'ERROR DB2 SQLCODE ' WS-SQLCODE-DISPLAY
               DELIMITED BY SIZE
               INTO WS-MSG-MENU
           END-STRING.
      *
       ENVIAR-MAPA.
           EXEC CICS SEND MAP(WS-MAPA)
                MAPSET(WS-MAPSET)
                FROM(BIBME06O)
                ERASE
                CURSOR
           END-EXEC.
      *
       RETORNAR.
           EXEC CICS RETURN
                TRANSID('MN06')
                COMMAREA(WS-COMMAREA)
                LENGTH(LENGTH OF WS-COMMAREA)
           END-EXEC.
      *
       SALIR.
           EXEC CICS RETURN END-EXEC.
