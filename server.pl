:- use_module(library(http/thread_httpd)).
:- use_module(library(http/http_dispatch)).
:- use_module(library(http/http_json)).

start_server(Port) :-
    (   http_current_server(_, Port)
    ->  format('Server already running at http://localhost:~w~n', [Port])
    ;   http_server(http_dispatch, [port(Port)]),
        format('Server running at http://localhost:~w~n', [Port])
    ).

stop_server(Port) :-
    (   http_current_server(_, Port)
    ->  http_stop_server(Port, []),
        format('Server stopped at port ~w~n', [Port]),
        true
    ;   true
    ).

:- http_handler(root(api/graph), graph_handler, []).
graph_handler(_Request) :-
    findall(
        _{id: ID, type: Type},
        entity(ID, Type, _),
        Nodes
    ),
    findall(
        _{id: FactID, source: S, target: O, label: P, cite: Src, kind: asserted, conf: Conf},
        fact(FactID, S, P, O, Src, Conf),
        AssertedEdges
    ),
    findall(
        _{source: X, target: Y, label: ancestor, kind: inferred, conf: Conf},
        (
            ancestor(X, Y),
            \+ fact(_, X, ancestor_of, Y, _, _),
            solve_conf(ancestor(X, Y), _, Conf)
        ),
        InferredEdges
    ),
    append(AssertedEdges, InferredEdges, Edges),
    reply_json_dict(_{nodes: Nodes, edges: Edges}).

:- http_handler(root(api/entity), add_entity_handler, [method(post)]).
add_entity_handler(Request) :-
    http_read_json_dict(Request, Data),
    atom_string(ID, Data.id),
    atom_string(Type, Data.type),
    (
        get_dict(start, Data, S),
        get_dict(end, Data, E),
        number(S), number(E)
    ->  Attrs = [era(S, E)]
    ;   Attrs = []
    ),
    (   add_entity(ID, Type, Attrs)
    ->  save_kb('saved.pl'),
        reply_json_dict(_{ok: true})
    ;   reply_json_dict(_{ok: false, error: 'Entity already exists.'}, [status(400)])
    ).

:- http_handler(root(api/fact), add_fact_handler, [method(post)]).
add_fact_handler(Request) :-
    http_read_json_dict(Request, Data),
    atom_string(FactID, Data.fact_id),
    atom_string(S, Data.subject),
    atom_string(P, Data.predicate),
    atom_string(O, Data.object),
    atom_string(Src, Data.source),
    Conf = Data.conf,
    (   add_fact(FactID, S, P, O, Src, Conf)
    ->  save_kb('saved.pl'),
        reply_json_dict(_{ok: true})
    ;   reply_json_dict(_{ok: false, error: 'Fact already exists.'}, [status(400)])
    ).

:- http_handler(root(.), home_handler, []).
home_handler(Request) :-
    http_reply_file('index.html', [], Request).
