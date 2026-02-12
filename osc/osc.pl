/*  Part of SWI-Prolog

    Author:        Samer Abdallah, adapted for SWI-Prolog packages
    E-mail:        samer.abdallah.00@gmail.com
    WWW:           https://github.com/samer--/plosc
    Copyright (c)  2009, Samer Abdallah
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

:- module(osc, [
    osc_now/2,              % -Seconds:int, -Fraction:int
    osc_now/1,              % -TS:osc_timestamp
    osc_mk_address/3,       % +Host:atom, +Port:nonneg, -Ref:osc_addr
    osc_split_address/3,    % +Ref:osc_addr, -Host:atom, -Port:nonneg
    osc_is_address/1,       % +Ref
    osc_send/3,             % +Ref, +Path:atom, +Args:list(osc_arg)
    osc_send/4,             % +Ref, +Path:atom, +Args:list(osc_arg), +Time:float
    osc_send_from/5,        % +Server, +Addr, +Path:atom, +Args, +Time:float
    osc_mk_server/2,        % +Port:nonneg, -Ref
    osc_start_server/1,     % +Ref
    osc_stop_server/1,      % +Ref
    osc_run_server/1,       % +Ref
    osc_del_handler/3,      % +Ref, +Path:atom, +Types:list(osc_arg)
    osc_add_handler/4,      % +Ref, +Path:atom, +Types:list(osc_arg), +Goal
    osc_add_handler_x/4,    % +Ref, +Path:atom, +Types:list(osc_arg), +Goal
    osc_time_ts/2           % ?Time:float, ?TS:osc_timestamp
]).

/** <module> Open Sound Control (OSC) client and server

This module provides an interface to the  Open Sound Control (OSC)
protocol via the liblo library. It supports  both sending and receiving
OSC messages.

## OSC Types

The following Prolog terms map to OSC argument types:

| **Prolog Term** | **OSC Type** | **Description** |
|:----------------|:-------------|:----------------|
| int(X)          | i            | 32-bit integer  |
| float(X)        | f            | Single precision float |
| double(X)       | d            | Double precision float |
| string(X)       | s            | String          |
| symbol(X)       | S            | Symbol          |
| true            | T            | True            |
| false           | F            | False           |
| nil             | N            | Nil             |
| inf             | I            | Infinitum       |

## Example

Send a message to a SuperCollider server:

```prolog
?- osc_mk_address(localhost, 57120, Addr),
   osc_send(Addr, '/s_new', [string(default), int(1000)]).
```

Create a server and register a handler:

```prolog
?- osc_mk_server(7770, Server),
   osc_add_handler(Server, '/test', [int(_)], my_handler),
   osc_start_server(Server).

my_handler(Path, Args) :-
    format("Received ~w: ~w~n", [Path, Args]).
```

@see https://opensoundcontrol.stanford.edu/
@see https://github.com/radarsat1/liblo
@license GPL-2.0-or-later
*/

:- meta_predicate osc_add_handler(+,+,+,2).
:- meta_predicate osc_add_handler_x(+,+,+,4).

:- use_foreign_library(foreign(osc4pl)).

%!  osc_mk_address(+Host:atom, +Port:nonneg, -Ref:osc_addr) is det.
%
%   Create an OSC address reference for sending messages.
%
%   @arg Host is the hostname or IP address (e.g., `localhost`)
%   @arg Port is the port number
%   @arg Ref is a blob atom representing the OSC destination

%!  osc_split_address(+Ref:osc_addr, -Host:atom, -Port:nonneg) is det.
%
%   Decompose an OSC address reference into host and port.

%!  osc_is_address(+Ref) is semidet.
%
%   True if Ref is an OSC address created by osc_mk_address/3.

%!  osc_send(+Ref:osc_addr, +Path:atom, +Args:list) is det.
%!  osc_send(+Ref:osc_addr, +Path:atom, +Args:list, +Time:float) is det.
%
%   Send an OSC message to Ref. osc_send/3  sends immediately. osc_send/4
%   sends scheduled for Time (a Unix timestamp as returned by get_time/1).
%
%   @arg Path is an atom like `'/synth/new'`
%   @arg Args is a list of typed arguments, e.g.,
%        `[int(440), float(0.5), string(hello)]`

osc_send(A, B, C) :-
    osc_send_now(A, B, C).
osc_send(A, B, C, T) :-
    T1 is T,
    osc_send_at(A, B, C, T1).

%!  osc_send_from(+Server, +Addr, +Path:atom, +Args:list, +Time:float) is det.
%
%   Like osc_send/4 but sets the return  address to that of the given
%   server.

osc_send_from(Srv, Targ, Path, Args, Time) :-
    T1 is Time,
    osc_send_from_at(Srv, Targ, Path, Args, T1).

%!  osc_now(-Secs:integer, -Frac:integer) is det.
%
%   Get the current OSC time as seconds and fraction (1/2^32 seconds).

%!  osc_now(-TS:osc_timestamp) is det.
%
%   Get the current OSC time as an =osc_ts(Secs,Fracs)= term.

osc_now(osc_ts(Secs, Fracs)) :-
    osc_now(Secs, Fracs).

%!  osc_time_ts(?Time:float, ?TS:osc_timestamp) is det.
%
%   Convert between a floating-point Unix  timestamp (as from get_time/1)
%   and an OSC timestamp term =osc_ts(Secs,Fracs)=.

osc_time_ts(Time, osc_ts(Secs, Fracs)) :-
    (   var(Time)
    ->  time_from_ts(Time, Secs, Fracs)
    ;   time_to_ts(Time, Secs, Fracs)
    ).

%!  osc_mk_server(+Port:nonneg, -Ref:osc_server) is det.
%
%   Create an OSC server on Port.

%!  osc_start_server(+Ref:osc_server) is det.
%
%   Run the server asynchronously in a new thread.

%!  osc_stop_server(+Ref:osc_server) is det.
%
%   Stop an asynchronous server thread.

%!  osc_run_server(+Ref:osc_server) is det.
%
%   Run the server synchronously in the  current thread (blocking). Send
%   the message =|/osc/stop|= to terminate the loop.

%!  osc_add_handler(+Ref, +Path:atom, +Types, +Goal:callable) is det.
%
%   Register Goal as a handler for  messages matching Path and Types on
%   the server Ref.
%
%   Types is a list  of  type   terms  like  =|[int(_),  string(_)]|= or
%   the atom =any= to match any argument types.
%
%   Goal is called as =|call(Goal, Path, Args)|=  where Args is a list
%   of typed values.

osc_add_handler(Ref, Path, Types, Goal) :-
    osc_add_method(Ref, Path, Types, Goal).

%!  osc_add_handler_x(+Ref, +Path:atom, +Types, +Goal:callable) is det.
%
%   Like osc_add_handler/4 but Goal receives  additional sender address
%   and timestamp information. Goal is called as
%   =|call(Goal, SenderAddr, Timestamp, Path, Args)|=.

osc_add_handler_x(Ref, Path, Types, Goal) :-
    osc_add_method_x(Ref, Path, Types, Goal).

%!  osc_del_handler(+Ref, +Path:atom, +Types) is det.
%
%   Remove a previously registered handler.

osc_del_handler(Ref, Path, Types) :-
    osc_del_method(Ref, Path, Types).


prolog:message(error(osc_error(Num, Msg, Path))) -->
    [ 'LIBOSC error ~w: ~w [~w]'-[Num, Msg, Path] ].
