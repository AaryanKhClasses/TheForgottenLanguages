% :- table ancestor/2 as incremental.

% Base Case (X -> Y)
ancestor(X, Y) :-
    fact(_, X, ancestor_of, Y, _, _).

% Recursive Case (X -> Y -> Z)
ancestor(X, Z) :-
    fact(_, X, ancestor_of, Y, _, _),
    ancestor(Y, Z).

common_ancestor(Lang1, Lang2, Ancestor) :-
    ancestor(Ancestor, Lang1),
    ancestor(Ancestor, Lang2),
    Lang1 \= Lang2.

related_languages(Lang1, Lang2) :-
    common_ancestor(Lang1, Lang2, _).

language_era(Lang, Start, End) :-
    entity(Lang, language, Attrs),
    member(era(Start, End), Attrs).

eras_overlap(S1, E1, S2, E2) :-
    S1 =< E2,
    S2 =< E1.

possible_contact(Lang1, Lang2) :-
    fact(_, Lang1, spoken_in, Region, _, _),
    fact(_, Lang2, spoken_in, Region, _, _),
    Lang1 \= Lang2,
    language_era(Lang1, S1, E1),
    language_era(Lang2, S2, E2),
    eras_overlap(S1, E1, S2, E2).

conflict(chronological_paradox(Anc, Desc), Reason) :-
    ancestor(Anc, Desc),
    language_era(Anc, AncStart, _),
    language_era(Desc, _, DescEnd),
    AncStart > DescEnd,
    format(atom(Reason), '~w (started ~w) cannot be an ancestor of ~w (ended ~w)', [Anc, AncStart, Desc, DescEnd]).

conflict(circular_lineage(Lang1, Lang2), Reason) :-
    ancestor(Lang1, Lang2),
    ancestor(Lang2, Lang1),
    Lang1 @< Lang2,
    format(atom(Reason), 'Circular lineage detected between ~w and ~w', [Lang1, Lang2]).

