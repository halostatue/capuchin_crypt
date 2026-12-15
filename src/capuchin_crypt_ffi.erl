-module(capuchin_crypt_ffi).
-export([crypt_erase/1, crypt_get/1, crypt_put/2, crypt_put_new/2]).

crypt_erase(Key) ->
    case has_put_new() of
        true ->
            persistent_term:erase({capuchin_crypt, Key});

        false ->
            crypt_trans(Key, fun() -> persistent_term:erase({capuchin_crypt, Key}) end)
    end.

crypt_get(Key) ->
    try persistent_term:get({capuchin_crypt, Key}) of
        Val -> {ok, Val}
    catch
        error:badarg -> {error, nil}
    end.

crypt_put(Key, Val) ->
    case has_put_new() of
        true -> do_crypt_put(Key, Val);
        false -> crypt_trans(Key, fun() -> do_crypt_put(Key, Val) end)
    end.

crypt_put_new(Key, Val) ->
    case has_put_new() of
        true ->
            try persistent_term:put_new({capuchin_crypt, Key}, Val) of
                ok -> {ok, nil}
            catch
                error:badarg -> {error, nil}
            end;

        false ->
            crypt_trans(Key, fun() -> do_crypt_put_new(Key, Val) end)
    end.

crypt_trans(Key, Fn) ->
    LockId = {{capuchin_crypt, Key}, self()},
    global:trans(LockId, Fn, [node()], infinity).

do_crypt_put_new(Key, Val) ->
    case crypt_get(Key) of
        {ok, _} -> {error, nil};
        {error, nil} ->
            do_crypt_put(Key, Val),
            {ok, nil}
    end.

do_crypt_put(Key, Val) ->
    persistent_term:put({capuchin_crypt, Key}, Val),
    nil.

has_put_new() ->
    erlang:function_exported(persistent_term, put_new, 2).
