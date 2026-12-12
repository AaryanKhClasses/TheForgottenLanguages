solve(true, true) :- !.

solve((A, B), (ProofA, ProofB)) :- !,
    solve(A, ProofA),
    solve(B, ProofB).

solve(Goal, verified(Goal)) :-
    (   predicate_property(Goal, built_in)
    ;   functor(Goal, fact, 6)
    ;   functor(Goal, entity, 3)
    ), !,
    call(Goal).

solve(Goal, rule(Goal, SubProof)) :-
    clause(Goal, Body),
    solve(Body, SubProof).

explain(Goal) :-
    solve(Goal, Proof),
    nl,
    print_proof(Proof, 0),
    nl.

print_proof(true, _) :- !.

print_proof((ProofA, ProofB), Indent) :- !,
    print_proof(ProofA, Indent),
    print_proof(ProofB, Indent).

print_proof(verified(fact(ID, S, P, O, Src, Conf)), Indent) :- !,
    tab(Indent),
    format('[FACT ~w] ~w --(~w)--> ~w (~w, ~w) ~n', [ID, S, P, O, Src, Conf]).

print_proof(verified(Goal), Indent) :- !,
    tab(Indent),
    format('[CHECK] ~w ~n', [Goal]).

print_proof(rule(Goal, SubProof), Indent) :- !,
    tab(Indent),
    format('[RULE] ~w because:~n', [Goal]),
    NextIndent is Indent + 4,
    print_proof(SubProof, NextIndent).

solve_conf(true, true, 1.0) :- !.

solve_conf((A, B), (ProofA, ProofB), Conf) :- !,
    solve_conf(A, ProofA, ConfA),
    solve_conf(B, ProofB, ConfB),
    Conf is min(ConfA, ConfB).

solve_conf(Goal, verified(Goal), FactConf) :-
    Goal = fact(_, _, _, _, _, FactConf), !,
    call(Goal).

solve_conf(Goal, verified(Goal), 1.0) :-
    (   predicate_property(Goal, built_in)
    ;   functor(Goal, entity, 3)
    ), !,
    call(Goal).

solve_conf(Goal, rule(Goal, SubProof), Conf) :-
    clause(Goal, Body),
    solve_conf(Body, SubProof, Conf).
