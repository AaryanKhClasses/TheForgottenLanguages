:- use_module(library(http/thread_httpd)).
:- use_module(library(http/http_dispatch)).
:- use_module(library(http/http_json)).

start_server(Port) :-
    http_server(http_dispatch, [port(Port)]),
    format('Server running at http://localhost:~w/api/graph~n', [Port]).

:- http_handler(root(api/graph), graph_handler, []).
graph_handler(_Request) :-
    findall(
        _{id: ID, type: Type},
        entity(ID, Type, _),
        Nodes
    ),
    findall(
        _{source: S, target: O, label: P, kind: asserted, conf: Conf},
        fact(_, S, P, O, _, Conf),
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

:- http_handler(root(.), home_handler, []).
home_handler(Request) :-
    http_reply_file('index.html', [], Request).
