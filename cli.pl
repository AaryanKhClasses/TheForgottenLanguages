server_port(8080).

start_cli :-
    writeln('\n=== Forgotten Languages Reasoning Engine ===\n'),
    writeln('Commands: list | why <X> -> <Y> | audit | save | load | explorer | quit\n'),
    repl_loop.

repl_loop :-
    write('> '),
    flush_output,
    read_line_to_string(user_input, RawLine),
    normalize_space(string(CleanLine), RawLine),
    (   CleanLine == "quit"
    ->  writeln('Exiting CLI. Goodbye!'),
        server_port(Port),
        stop_server(Port)
    ;   handle_command(CleanLine),
        repl_loop
    ).

handle_command("") :- !.

handle_command("list") :- !,
    writeln('\n-- Entities --'),
    forall(entity(ID, Type, Attrs), format('    ~w (~w): ~w~n', [ID, Type, Attrs])),
    writeln('\n-- Facts --'),
    forall(fact(ID, S, P, O, Src, Conf), format('    ~w: ~w --(~w)--> ~w (~w, ~w)~n', [ID, S, P, O, Src, Conf])),
    nl.

handle_command("audit") :- !,
    audit_kb.

handle_command("save") :- !,
    save_kb('saved.pl'),
    writeln('Saved to saved.pl\n').

handle_command("load") :- !,
    load_kb('saved.pl'),
    writeln('Loaded from saved.pl\n').

handle_command("explorer") :- !,
    server_port(Port),
    start_server(Port),
    writeln("").

handle_command(Cmd) :-
    sub_string(Cmd, 0, 4, _, "why "), !,
    sub_string(Cmd, 4, _, 0, Query),
    split_string(Query, "->", " ", [RawX, RawY]),
    atom_string(X, RawX),
    atom_string(Y, RawY),
    (   explain(ancestor(X, Y))
    ->  true
    ;   format('No ancestry path found from ~w to ~w.~n', [X, Y])
    ).

handle_command(Unknown) :-
    format('Unknown command: "~w".~n~n', [Unknown]).
