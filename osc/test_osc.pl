/*  Part of SWI-Prolog

    Author:        SWI-Prolog Contributors
    WWW:           http://www.swi-prolog.org
    Copyright (c)  2024, SWI-Prolog Contributors
    All rights reserved.

    Redistribution and use in source and binary forms, with or without
    modification, are permitted provided that the following conditions
    are met:

    1. Redistributions of source code must retain the above copyright
       notice, this list of conditions and the following disclaimer.

    2. Redistributions in binary form must reproduce the above copyright
       notice, this list of conditions and the following disclaimer in
       the documentation and/or other materials provided with the
       distribution.

    THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS
    "AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT
    LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS
    FOR A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE
    COPYRIGHT OWNER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT,
    INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING,
    BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES;
    LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER
    CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT
    LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN
    ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE
    POSSIBILITY OF SUCH DAMAGE.
*/

:- module(test_osc, [test_osc/0]).
:- use_module(library(plunit)).
:- use_module(library(osc)).

test_osc :-
    run_tests([ osc_address,
                osc_time,
                osc_server
              ]).

:- begin_tests(osc_address).

test(mk_address, [true(nonvar(Addr))]) :-
    osc_mk_address(localhost, 7770, Addr).

test(split_address, [true((Host == '127.0.0.1', Port == 7770))]) :-
    osc_mk_address(localhost, 7770, Addr),
    osc_split_address(Addr, Host, Port).

test(is_address, [true]) :-
    osc_mk_address(localhost, 7770, Addr),
    osc_is_address(Addr).

test(not_address, [fail]) :-
    osc_is_address(foo).

:- end_tests(osc_address).

:- begin_tests(osc_time).

test(osc_now, [true((Secs > 0, Frac >= 0))]) :-
    osc_now(Secs, Frac).

test(osc_now_ts, [true(TS = osc_ts(_, _))]) :-
    osc_now(TS).

test(time_roundtrip, [true(abs(Time2 - Time1) < 1.0)]) :-
    get_time(Time1),
    osc_time_ts(Time1, TS),
    osc_time_ts(Time2, TS).

:- end_tests(osc_time).

:- begin_tests(osc_server).

test(mk_server, [true(nonvar(Server))]) :-
    osc_mk_server(17770, Server).

:- end_tests(osc_server).
