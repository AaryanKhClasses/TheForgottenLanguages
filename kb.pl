:- dynamic entity/3.
:- dynamic fact/6.

% Entities(ID, Type, Attributes)
entity(proto_indo_european, language_family, [era(-4500, -2500)]).
entity(hittite, language, [era(-1650, -1180), status(extinct)]).

% Fact(FactID, Subject, Predicate, Object, Source, Confidence)
fact(f001, proto_indo_european, ancestor_of, hittite, src_melchert_1994, 0.98).

add_entity(ID, Type, Attrs) :-
    (   entity(ID, _, _)
    ->  format('Error: Entity ~w already exists.~n', [ID]), fail
    ;   assertz(entity(ID, Type, Attrs))
    ).

add_fact(FactID, S, P, O, Src, Conf) :-
    (   fact(FactID, _, _, _, _, _)
    ->  format('Error: Fact ~w already exists.~n', [FactID]), fail
    ;   \+ entity(S, _, _)
    ->  format('Error: Unknown subject entity ~w.~n', [S]), fail
    ;   \+ entity(O, _, _)
    ->  format('Error: Unknown object entity ~w.~n', [O]), fail
    ;   assertz(fact(FactID, S, P, O, Src, Conf))
    ).

save_kb(File) :-
    setup_call_cleanup(
        open(File, write, Stream),
        (
            forall(
                entity(ID, Type, Attrs),
                format(Stream, '~q.~n', [entity(ID, Type, Attrs)])
            ),
            forall(
                fact(ID, S, P, O, Src, Conf),
                format(Stream, '~q.~n', [fact(ID, S, P, O, Src, Conf)])
            )
        ),
        close(Stream)
    ).

load_kb(File) :-
    retractall(entity(_, _, _)),
    retractall(fact(_, _, _, _, _, _)),
    consult(File).
