:- module(ceritolog,
[
tablero/2, % tablero(+N,?Tablero)
% Devuelve un tablero de tamaño N vacío, o sea una matriz que representa un
% tablero vacío de juego como la descrita en la letra del laboratorio.

fin_del_juego/4, % fin_del_juego(+Tablero,?P1,?P2,?Ganador)
% Dado un tablero, el predicado es verdadero si el tablero representa un juego
% finalizado, y devuelve % la cantidad de puntos del jugador 1 en P1, la
% cantidad de puntos del jugador 2 en P2, y un string % que indica si alguno
% ganó, en el formato: “Gana el jugador 1”, “Gana el jugador 2”, o “Empate”.
% En caso de que no sea el fin del juego, el predicado falla.
 
jugada_humano/8, % jugada_humano(+Tablero,+Turno,+F,+C,+D,?Tablero2,?Turno2,?Celdas)
% Se le envía un tablero, de quién es el turno (1 o 2) y la línea elegida por el
% jugador humano con las variables F-C-D, y devuelve: el tablero modificado con
% la línea marcada (y celdas marcadas en caso de que sea necesario), de quién es
% el siguiente turno (Turno2), y una lista de celdas que se capturaron con esta
% acción en formato [Fila,Columna]. Por ejemplo: [[1,2],[1,3]]

jugada_maquina/9, % jugada_maquina(+Tablero,+Turno,+Nivel,?F,?C,?D,?Tablero2,?Turno2,?Celdas)
% Se le envía un tablero, de quién es el turno (1 o 2) y el Nivel de minimax,
% debe elegir una jugada a realizar por el jugador controlado por la computadora.
% El predicado devuelve: el tablero modificado luego de la jugada, de quién es
% el siguiente turno (Turno2), y una lista de celdas que se cerraron con esta
% acción en formato [Fila,Columna], de la misma forma que en el predicado anterior.

sugerencia_jugada/6 % sugerencia_jugada(+Tablero,+Turno,+Nivel,?F,?C,?D)
% Utiliza la estrategia de minimax para calcular una buena jugada para sugerirle
% a un jugador humano.
]).

% AUXILIAR ------------------------------------------------------------
% casillero_capturado2(+T, +F, +C, ?J) ← (F, C) es un casillero de T capturado por J.

casillero_capturado2(T, F, C, J) :-
    arg(F, T, Fila), % m(f(c(H, V, J), c(H, V, J)),f(c(H, V, J), c(H, V, J)).
    arg(C, Fila, Celda), % f(c(H, V, J), c(H, V, J)).
    arg(1, Celda, true), % c(true, V, J)
    arg(2, Celda, true), % c(H, true, J)

    C2 is C + 1,
    arg(C2, Fila, Celda3),
    arg(2, Celda3, true),

    F2 is F + 1,
    arg(F2, T, Fila2),
    arg(C, Fila2, Celda2),
    arg(1, Celda2, true),
    arg(3,Celda,J).
% ---------------------------------------------------------------------

% fin_del_juego(+Tablero,?P1,?P2,?Ganador) ← Dado un tablero, el predicado es verdadero si el tablero representa un juego
% finalizado, y devuelve % la cantidad de puntos del jugador 1 en P1, la
% cantidad de puntos del jugador 2 en P2, y un string % que indica si alguno
% ganó, en el formato: “Gana el jugador 1”, “Gana el jugador 2”, o “Empate”.
% En caso de que no sea el fin del juego, el predicado falla.

fin_del_juego(T,P1,P2,G) :- 
	coordenadas(T,L1,L2,L3), % creamos listas L1,L2,L3 para iterar con maplist
    maplist(casillero_capturado2,L1,L2,L3,Jugadores), % obtenemos una lista con los casilleros capturados y por  quien
    contar(Jugadores,P1,P2),
    (P1 < P2 -> G = 'Gana el jugador 2' ; P2 < P1 -> G ='Gana el jugador 1'; G= 'Empate').

% AUXILIARES ------------------------------------------------------------
% contar(+Lista, ?Cantidad_de_1, ?Cantidad_de_2) ← Cantidad_de_1 Cantidad_de_2 son la cantidad de
% 1's y de 2's respectivamente pertenecientes a la lista L.

contar([],0,0).
contar([1|Resto], N1, N2) :-
    contar(Resto, N1R, N2),
    N1 is N1R + 1.
contar([2|Resto], N1, N2) :-
    contar(Resto, N1, N2R),
    N2 is N2R + 1.

% repetir_elemento(+X, +N, ?L) ← L es una lista que contiene al elemento X repetido N veces.

repetir_elemento(_, 0, []).
repetir_elemento(X, N, [X|R]) :-
    N > 0,
    N1 is N - 1,
    repetir_elemento(X, N1, R).

% repetir_cada_elemento(+X, +N, ?Resultado) ← Resultado es una lista con cada uno de los elementos 
% de la lista X repetidos N veces.

repetir_cada_elemento([],_, []).
repetir_cada_elemento([X|Xs], N, Resultado) :-
    repetir_elemento(X, N, Parte),
    repetir_cada_elemento(Xs, N, Resto),
    append(Parte, Resto, Resultado).

% repetir_lista(+L, +N, ?Resultado) ← Resultado es la lista L repetida N veces.

repetir_lista(_, 0, []).
repetir_lista(L, N, Resultado) :-
    N > 0,
    N1 is N - 1,
    repetir_lista(L, N1, Resto),
    append(L, Resto, Resultado).

% coordenadas(T, L1, L2, L3) ← L1, L2, L3 son listas que permitan iterar por cada casillero del tablero con maplist
% para saber que jugador lo capturó, en L1 se pone el tablero T por el numero de casilleros, L2 se usa para iterar en las filas y L3 para iterar 
% por columnas.
% Ejemplo : para tablero 4x4 que tiene 9 casilleros L1 = [T,T,T,T,T,T,T,T,T] L2 = [1,1,1,2,2,2,3,3,3] L3 = [1,2,3,1,2,3,1,2,3]

coordenadas(T,L1,L2,L3) :-
    T =.. [m|FilaList],     % [f(...), f(...), f(...)]
    length(FilaList, Filas), 
    F is Filas -1 , % F es la cantidad de filas
    FR is F*F, % cantidad de casilleros del tablero
    length(L1,FR), 
    maplist(=(T),L1), % L1 es la lista de tableros
    numlist(1,F,Num), 
    repetir_lista(Num,F,L3),
    repetir_cada_elemento(Num,F,L2).
% ---------------------------------------------------------------------

% tablero(+N, -Tablero) ← Tablero es una matriz NxN vacía con celdas c(false,false,0).

tablero(N, Tablero) :-
    length(Filas, N),
    maplist(fila_vacia(N), Filas),
    Tablero =.. [m | Filas].

% AUXILIAR ------------------------------------------------------------

% fila_vacia(+N, -Fila) ← Fila es una fila de N celdas vacías.

fila_vacia(N, Celdas) :-
    length(Lista, N),
    maplist(=(c(false,false,0)), Lista),
    Fila =.. [f | Lista],
    Celdas = Fila.

% agregar_al_principio(+Elem, +Lista, ?Res) ← Res es una lista tal que head = Elem y tail = Lista.

agregar_al_principio(Elem, Lista, [Elem | Lista]).

% otro_turno(+N, ?M) ← M es el contrincante de N.

otro_turno(1, 2).
otro_turno(2, 1).

% determinar_turno(+Celdas, +Turno, ?Turno2) ← Determina el turno en base a la ultima jugada, 
% si el jugador capturo 1 o 2 casilleros vuelve a tener el turno, sino no.

determinar_turno(Celdas, Turno, Turno2) :-
    ( Celdas == [] ->
        otro_turno(Turno, Turno2)
    ;
        Turno2 = Turno
    ).

% casillero_capturado(+T, +F, +C) ← (F, C) es un casillero de T que esta capturado.
% Utiliza la formula F-C-h, F-C-v, (F+1)-C-h, F-(C+1)-v para chequear si el casillero (F, C) esta capturado sino falla.

casillero_capturado(T, F, C) :-
    arg(F, T, Fila), % m(f(c(H, V, J), c(H, V, J)),f(c(H, V, J), c(H, V, J)).
    arg(C, Fila, Celda), % f(c(H, V, J), c(H, V, J)).
    arg(1, Celda, true), % c(true, V, J)
    arg(2, Celda, true), % c(H, true, J)

    C2 is C + 1,
    arg(C2, Fila, Celda3),
    arg(2, Celda3, true),

    F2 is F + 1,
    arg(F2, T, Fila2),
    arg(C, Fila2, Celda2),
    arg(1, Celda2, true).

% modificar_tablero(+Tablero2, +F, +C, +h) ← En el Tablero2 marca una linea en la posicion 
% horizontal superior de la celda (F, C).

modificar_tablero(Tablero2, F, C, h) :-
    arg(F, Tablero2, Fila), 
    arg(C, Fila, Celda), 
    setarg(1, Celda, true).

% modificar_tablero(+Tablero2, +F, +C, +v) ← En el Tablero2 marca una linea en la posicion 
% vertical izquierda de la celda (F, C).

modificar_tablero(Tablero2, F, C, v) :-
    arg(F, Tablero2, Fila), 
    arg(C, Fila, Celda), 
    setarg(2, Celda, true).

% capturadas_en_la_jugada(+Tablero, +Turno, +F, +C, +CeldaPrev, ?Resultado) ← Resultado es
% una lista de las celdas capturadas en la ultima jugada.

capturadas_en_la_jugada(Tablero, Turno, F, C, CeldaPrev, CeldaPrev) :-
    \+ casillero_capturado(Tablero, F, C), !.

capturadas_en_la_jugada(Tablero, Turno, F, C, CeldaPrev, Resultado) :-
    casillero_capturado(Tablero, F, C),
    arg(F, Tablero, Fila), 
    arg(C, Fila, Celda), 
    setarg(3, Celda, Turno),
    agregar_al_principio([F, C], CeldaPrev, Resultado).

% ---------------------------------------------------------------------

% jugada_humano(+Tablero,+Turno,+F,+C,+D,?Tablero2,?Turno2,?Celdas)
% Se le envía un tablero, de quién es el turno (1 o 2) y la línea elegida por el
% jugador humano con las variables F-C-D, y devuelve: el tablero modificado con
% la línea marcada (y celdas marcadas en caso de que sea necesario), de quién es
% el siguiente turno (Turno2), y una lista de celdas que se capturaron con esta
% acción en formato [Fila,Columna]. 
% Por ejemplo: [[1,2],[1,3]]

jugada_humano(Tablero, Turno, F, C, D, Tablero2, Turno2, Celdas):-
    D = h,
    jugada_valida(Tablero, F, C, h),
    duplicate_term(Tablero, Tablero2),  % Clon del tablero original
    modificar_tablero(Tablero2, F, C, D),
    capturadas_en_la_jugada(Tablero2, Turno, F, C, [], Celda),
    F2 is F - 1,
    capturadas_en_la_jugada(Tablero2, Turno, F2, C, Celda, Celdas),
    determinar_turno(Celdas, Turno, Turno2).

jugada_humano(Tablero, Turno, F, C, D, Tablero2, Turno2, Celdas):-
    D = v,
    jugada_valida(Tablero, F, C, v),
    duplicate_term(Tablero, Tablero2),  % Clon del tablero original
    modificar_tablero(Tablero2, F, C, D),
    capturadas_en_la_jugada(Tablero2, Turno, F, C, [], Celda),
    C2 is C - 1,
    capturadas_en_la_jugada(Tablero2, Turno, F, C2, Celda, Celdas),
    determinar_turno(Celdas, Turno, Turno2).

% jugada_maquina(+Tablero,+Turno,+Nivel,?F,?C,?D,?Tablero2,?Turno2,?Celdas)
% Se le envía un tablero, de quién es el turno (1 o 2) y el Nivel de minimax,
% debe elegir una jugada a realizar por el jugador controlado por la computadora.
% El predicado devuelve: el tablero modificado luego de la jugada, de quién es
% el siguiente turno (Turno2), y una lista de celdas que se cerraron con esta
% acción en formato [Fila,Columna], de la misma forma que en el predicado anterior.

jugada_maquina(Tablero, Turno, Nivel, F, C, D,Tablero2, Turno2, Celdas):-
    sugerencia_jugada(Tablero, Turno, Nivel, F, C, D),
    jugada_humano(Tablero, Turno, F, C, D, Tablero2, Turno2, Celdas).

% sugerencia_jugada(+Tablero,+Turno,+Nivel,?F,?C,?D) ← 
% Utiliza la estrategia de minimax para calcular una buena jugada para sugerirle
% a un jugador humano.

sugerencia_jugada(Tablero, Turno, Nivel, F, C, D) :-
    obtener_jugadas_legales(Tablero, Jugadas),
    evaluar_jugadas(Jugadas, Tablero, Turno, Nivel, JugadasConValor),
    seleccionar_mejor_jugada(JugadasConValor, Turno, [F, C, D]).

% AUXILIARES ------------------------------------------------------------
% obtener_jugadas_legales(+Tablero, -Jugadas) ← Jugadas es una lista de listas [F, C, D] 
% con las jugadas posibles en el tablero Tablero.

obtener_jugadas_legales(Tablero, Jugadas) :-
    findall([F,C,D], jugada_valida(Tablero, F, C, D), Jugadas).

% evaluar_jugadas(+Jugadas, +Tablero, +Turno, +Nivel, -Resultado) ← Resultado es una lista con
% elementos de la forma [[F,C,D], Valor]

% Caso base (no hay más jugadas)
evaluar_jugadas([], _, _, _, []).

% Caso recursivo
evaluar_jugadas([[F,C,D] | Resto], Tablero, Turno, Nivel, [[[F,C,D], Valor] | RestoValores]) :-
    ( jugada_humano(Tablero, Turno, F, C, D, Tablero2, Turno2, _) ->
        NuevoNivel is Nivel - 1,
        minimax(Tablero2, Turno2, NuevoNivel, Valor)
    ; Valor = -9999  % jugada inválida
    ),
    evaluar_jugadas(Resto, Tablero, Turno, Nivel, RestoValores).

% seleccionar_mejor_jugada(+JugadasConValor, +Turno, -JugadaElegida) ← JugadaElegida es la jugada 
% con mejor valor en base al Turno.

seleccionar_mejor_jugada(JugadasConValor, 1, [F,C,D]) :-
    seleccionar_max(JugadasConValor, [F,C,D]).
seleccionar_mejor_jugada(JugadasConValor, 2, [F,C,D]) :-
    seleccionar_min(JugadasConValor, [F,C,D]).

% seleccionar_max(+Lista, -MejorJugada) ← MejorJugada es la jugada de Lista con el mayor
% valor.

seleccionar_max([[[F,C,D], V] | Resto], Mejor) :-
    seleccionar_max_aux(Resto, [[F,C,D], V], Mejor).

% seleccionar_max_aux(+Lista, +Ac, ?Res) ← Res es la jugada de Lista con el mayor
% valor.

seleccionar_max_aux([], [[F,C,D], _], [F,C,D]).
seleccionar_max_aux([[[F1,C1,D1], V1] | Resto], [[F0,C0,D0], V0], Mejor) :-
    ( V1 > V0 ->
        Nuevo = [[F1,C1,D1], V1]
    ;
        Nuevo = [[F0,C0,D0], V0]
    ),
    seleccionar_max_aux(Resto, Nuevo, Mejor).

% seleccionar_min(+Lista, -MejorJugada) ← MejorJugada es la jugada de Lista con el menor
% valor.

seleccionar_min([[[F,C,D], V] | Resto], Mejor) :-
    seleccionar_min_aux(Resto, [[F,C,D], V], Mejor).

% seleccionar_min_aux(+Lista, +Ac, ?Res) ← Res es la jugada de Lista con el menor
% valor.

seleccionar_min_aux([], [[F,C,D], _], [F,C,D]).
seleccionar_min_aux([[[F1,C1,D1], V1] | Resto], [[F0,C0,D0], V0], Mejor) :-
    ( V1 < V0 ->
        Nuevo = [[F1,C1,D1], V1]
    ;
        Nuevo = [[F0,C0,D0], V0]
    ),
    seleccionar_min_aux(Resto, Nuevo, Mejor).

% minimax(+Tablero, +Turno, +Nivel, -Valor) ← Valor es la evaluación del tablero para 
% el jugador Turno, usando el algoritmo Minimax.
% Si Nivel = 0 se aplica la función heurística.
% Si el juego ya terminó calcula la diferencia real de puntos (P1 - P2 o P2 - P1).
% Si el juego continúa evalúa recursivamente todas las jugadas posibles hasta profundidad Nivel.

minimax(Tablero, _, 0, Valor) :-
    evaluar_heuristica(Tablero, Turno, Valor).

minimax(Tablero, Turno, _, Valor) :-
    fin_del_juego(Tablero, P1, P2, _),
    (Turno = 1 -> Valor is P1 - P2 ; Valor is P2 - P1).

minimax(Tablero, Turno, Nivel, Valor) :-
    obtener_jugadas_legales(Tablero, Jugadas),
    Nivel > 0,
    evaluar_jugadas(Jugadas, Tablero, Turno, Nivel, JugadasConValor),
    (Turno = 1 -> seleccionar_max_valor(JugadasConValor, Valor)
                ; seleccionar_min_valor(JugadasConValor, Valor)).

% seleccionar_max_valor(+JugadasConValor, -Mejor) ← Mejor es el mayor valor de las jugadas de 
% JugadasConValor.

seleccionar_max_valor([[[_,_,_], V] | Resto], Mejor) :-
    seleccionar_max_valor_aux(Resto, V, Mejor).

% seleccionar_max_valor_aux(+JugadasConValor, +Ac, -Valor) ← Valor es el mayor valor de las 
% jugadas de JugadasConValor.

seleccionar_max_valor_aux([], V, V).
seleccionar_max_valor_aux([[[_,_,_], V1] | Resto], V0, Mejor) :-
    ( V0 >= V1 -> Max = V0 ; Max = V1 ),
    seleccionar_max_valor_aux(Resto, Max, Mejor).

% seleccionar_min_valor(+JugadasConValor, -Valor) ← Valor es el menor valor de las jugadas de 
% JugadasConValor.

seleccionar_min_valor([[[_,_,_], V] | Resto], Mejor) :-
    seleccionar_min_valor_aux(Resto, V, Mejor).

% seleccionar_min_valor_aux(+JugadasConValor, +Ac, -Valor) ← Valor es el menor valor de las 
% jugadas de JugadasConValor.

seleccionar_min_valor_aux([], V, V).
seleccionar_min_valor_aux([[[_,_,_], V1] | Resto], V0, Mejor) :-
    ( V1 >= V0 -> Min = V0 ; Min = V1 ),
    seleccionar_min_valor_aux(Resto, Min, Mejor).

% evaluar_heuristica(+Tablero, Turno, -Valor) ← Valor es una estimación del estado actual del 
% Tablero segun Turno.

evaluar_heuristica(Tablero, Turno, Valor) :-
    estimar_puntaje(Tablero, P1, P2),
    (Turno = 1 -> Valor is P1 - P2 ; Valor is P2 - P1).

% estimar_puntaje(+Tablero, -P1, -P2)  ← P1 y P2 son la cantidad de casillas capturadas por los 
% jugadores 1 y 2 respectivamente en el tablero T.

estimar_puntaje(Tablero, P1, P2) :-
    findall([F1,C1], casillero_capturado2(Tablero, F1, C1, 1), R1),
    findall([F2,C2], casillero_capturado2(Tablero, F2, C2, 2), R2),
    cant_elementos(R1, P1),
    cant_elementos(R2, P2).

% cant_elementos(+Lista, -N) ← N es la cantidad de elementos en la lista Lista.

cant_elementos([], 0).
cant_elementos([_|R], N) :-
    cant_elementos(R, N1),
    N is N1 + 1.

% jugada_valida(+Tablero, +F, +C, +D) ← (F, C, D) es una jugada valida en Tablero.

jugada_valida(Tablero, F, C, h) :-
    functor(Tablero, _, NumFilas),  % Cantidad de filas de Tablero
    between(1, NumFilas, F),
    arg(F, Tablero, Fila),
    functor(Fila, _, NumCols),
    CMax is NumCols - 1,
    between(1, CMax, C),
    arg(C, Fila, Celda),
    arg(1, Celda, false).

jugada_valida(Tablero, F, C, v) :-
    functor(Tablero, _, NumFilas),
    FMax is NumFilas - 1,
    between(1, FMax, F),
    arg(F, Tablero, Fila),
    functor(Fila, _, NumCols),
    between(1, NumCols, C),
    arg(C, Fila, Celda),
    arg(2, Celda, false).

% ---------------------------------------------------------------------