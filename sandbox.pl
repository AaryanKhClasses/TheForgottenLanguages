assume(TempFact, Goal) :-
    TempFact = fact(ID, S, P, O, Src, Conf),
    setup_call_cleanup(
        add_fact(ID, S, P, O, Src, Conf),
        (
            format('~n--- Assuming fact: ~w --(~w)--> ~w (~w, ~w)~n', [S, P, O, Src, Conf]),
            call(Goal)
        ),
        (
            retractall(fact(ID, _, _, _, _, _)),
            format('--- Rolled back assumption of fact ~w ---~n~n', [ID])
        )
    ).
