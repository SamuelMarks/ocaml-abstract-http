(** Strongly-typed object-oriented class layer wrapping core HTTP, streaming,
    and event-loop handles with uniform [closable] lifecycle semantics. *)

open Result_syntax

(** Uniform structural interface shared by every closeable resource object. *)
class type closable = object
  (** Checks whether the underlying C resource has been closed.
      @return [true] when closed, [false] when open. *)
  method is_closed : bool

  (** Idempotently closes and releases the underlying C resource.
      @return [Ok ()] or [Error err]. *)
  method close : (unit, Error.t) result
end

(** Virtual base class inherited by all concrete SDK resource wrapper objects. *)
class virtual resource_base =
  object
    (** Tracks initialization of the resource wrapper instance. *)
    val mutable initialized = false

    (** Marks the resource wrapper instance initialized upon construction. *)
    initializer initialized <- true

    (** Checks whether the underlying C resource has been closed.
        @return [true] when closed, [false] when open. *)
    method virtual is_closed : bool

    (** Idempotently closes and releases the underlying C resource.
        @return [Ok ()] or [Error err]. *)
    method virtual close : (unit, Error.t) result
  end

(** Object-oriented wrapper around a validated [Headers.t] collection.
    @param initial_hdrs Underlying [Headers.t] handle. *)
class headers_obj (initial_hdrs : Headers.t) =
  object
    (** Inherits uniform [resource_base] lifecycle contract. *)
    inherit resource_base

    (** Backing functional [Headers.t] handle. *)
    val hdrs = initial_hdrs

    (** Touches [initialized] to link base lifecycle state. *)
    initializer ignore (Sys.opaque_identity initialized)

    (** Checks whether this headers collection is closed.
        @return [true] when closed. *)
    method is_closed = Headers.is_closed hdrs

    (** Closes the underlying [Headers.t] handle.
        @return [Ok ()] or [Error err]. *)
    method close = Headers.close hdrs

    (** Accesses the underlying functional [Headers.t] handle.
        @return Wrapped [Headers.t]. *)
    method raw_handle = hdrs

    (** Appends a validated [(name, value)] header pair.
        @param name Validated [Types.Header_name.t].
        @param value Header value string.
        @return [Ok ()] or [Error err]. *)
    method add name value = Headers.add name value hdrs

    (** Validates a raw header [key] and appends [(key, value)].
        @param key Raw header key string.
        @param value Header value string.
        @return [Ok ()] or [Error err]. *)
    method add_raw key value = Headers.add_raw_checked key value hdrs

    (** Looks up [name] case-insensitively.
        @param name Validated header field name.
        @return [Ok (Some v)], [Ok None], or [Error err]. *)
    method get name = Headers.get name hdrs

    (** Removes all headers matching [name].
        @param name Validated header field name.
        @return [Ok ()] or [Error err]. *)
    method remove name = Headers.remove name hdrs

    (** Queries the number of stored headers.
        @return [Ok count] or [Error err]. *)
    method count = Headers.count hdrs

    (** Materializes all headers as an association list.
        @return [Ok pairs] or [Error err]. *)
    method to_list = Headers.to_list hdrs
  end

(** Object-oriented wrapper around an RFC 6265 [Cookie_jar.t].
    @param initial_jar Underlying [Cookie_jar.t] handle. *)
class cookie_jar_obj (initial_jar : Cookie_jar.t) =
  object
    (** Inherits uniform [resource_base] lifecycle contract. *)
    inherit resource_base

    (** Backing functional [Cookie_jar.t] handle. *)
    val jar = initial_jar

    (** Touches [initialized] to link base lifecycle state. *)
    initializer ignore (Sys.opaque_identity initialized)

    (** Checks whether this cookie jar is closed.
        @return [true] when closed. *)
    method is_closed = Cookie_jar.is_closed jar

    (** Closes the underlying [Cookie_jar.t] handle.
        @return [Ok ()] or [Error err]. *)
    method close = Cookie_jar.close jar

    (** Accesses the underlying functional [Cookie_jar.t] handle.
        @return Wrapped [Cookie_jar.t]. *)
    method raw_handle = jar

    (** Sets a [(name, value)] cookie entry.
        @param name Cookie name.
        @param value Cookie value.
        @return [Ok ()] or [Error err]. *)
    method set name value = Cookie_jar.set name value jar

    (** Looks up a cookie value by [name].
        @param name Cookie name.
        @return [Ok (Some value)], [Ok None], or [Error err]. *)
    method get name = Cookie_jar.get name jar

    (** Parses a raw [Set-Cookie] header string into the jar.
        @param raw Raw [Set-Cookie] header value.
        @return [Ok ()] or [Error err]. *)
    method parse_set_cookie raw = Cookie_jar.parse_set_cookie raw jar

    (** Builds an outgoing [Cookie] header string filtered for [?request_url].
        @param request_url Optional target request URL.
        @param () Unit argument.
        @return [Ok (Some header)], [Ok None], or [Error err]. *)
    method build_header ?request_url () =
      Cookie_jar.build_header ?request_url jar

    (** Queries the number of stored cookies.
        @return [Ok count] or [Error err]. *)
    method count = Cookie_jar.count jar

    (** Materializes all stored [Cookie_jar.Cookie.t] records.
        @return [Ok cookies] or [Error err]. *)
    method cookies = Cookie_jar.cookies jar
  end

(** Object-oriented wrapper around an outgoing [Request.t].
    @param initial_req Underlying [Request.t] handle. *)
class request_obj (initial_req : Request.t) =
  object
    (** Inherits uniform [resource_base] lifecycle contract. *)
    inherit resource_base

    (** Backing functional [Request.t] handle. *)
    val req = initial_req

    (** Touches [initialized] to link base lifecycle state. *)
    initializer ignore (Sys.opaque_identity initialized)

    (** Checks whether this request handle is closed.
        @return [true] when closed. *)
    method is_closed = Request.is_closed req

    (** Closes the underlying [Request.t] handle.
        @return [Ok ()] or [Error err]. *)
    method close = Request.close req

    (** Accesses the underlying functional [Request.t] handle.
        @return Wrapped [Request.t]. *)
    method raw_handle = req

    (** Reads the configured destination URL.
        @return [Ok url_opt] or [Error err]. *)
    method url = Request.url req

    (** Updates the destination [url].
        @param url Destination URL string.
        @return [Ok ()] or [Error err]. *)
    method set_url url = Request.set_url url req

    (** Queries the configured [Types.Method.t].
        @return [Ok method_] or [Error err]. *)
    method method_ = Request.method_ req

    (** Updates the HTTP method [m].
        @param m Desired [Types.Method.t].
        @return [Ok ()] or [Error err]. *)
    method set_method m = Request.set_method m req

    (** Appends a validated [(name, value)] header.
        @param name Validated [Types.Header_name.t].
        @param value Header value string.
        @return [Ok ()] or [Error err]. *)
    method add_header name value = Request.add_header name value req

    (** Looks up a request header by [name].
        @param name Validated [Types.Header_name.t].
        @return [Ok (Some v)], [Ok None], or [Error err]. *)
    method header name = Request.header name req

    (** Materializes all request headers.
        @return [Ok pairs] or [Error err]. *)
    method headers = Request.headers req

    (** Replaces the binary request body [payload].
        @param payload Binary [Payload.t].
        @return [Ok ()] or [Error err]. *)
    method set_body payload = Request.set_body payload req

    (** Queries the current body byte length.
        @return [Ok length] or [Error err]. *)
    method body_length = Request.body_length req
  end

(** Object-oriented wrapper around an incoming [Response.t].
    @param initial_res Underlying [Response.t] handle. *)
class response_obj (initial_res : Response.t) =
  object
    (** Inherits uniform [resource_base] lifecycle contract. *)
    inherit resource_base

    (** Backing functional [Response.t] handle. *)
    val res = initial_res

    (** Touches [initialized] to link base lifecycle state. *)
    initializer ignore (Sys.opaque_identity initialized)

    (** Checks whether this response handle is closed.
        @return [true] when closed. *)
    method is_closed = Response.is_closed res

    (** Closes the underlying [Response.t] handle.
        @return [Ok ()] or [Error err]. *)
    method close = Response.close res

    (** Accesses the underlying functional [Response.t] handle.
        @return Wrapped [Response.t]. *)
    method raw_handle = res

    (** Queries the validated [Types.Status_code.t].
        @return [Ok status] or [Error err]. *)
    method status = Response.status res

    (** Checks whether status is `2xx` [Success].
        @return [Ok is_2xx] or [Error err]. *)
    method is_success = Response.is_success res

    (** Looks up a response header by [name].
        @param name Validated [Types.Header_name.t].
        @return [Ok (Some v)], [Ok None], or [Error err]. *)
    method header name = Response.header name res

    (** Materializes all response headers.
        @return [Ok pairs] or [Error err]. *)
    method headers_list = Response.headers_list res

    (** Copies the binary response body as [string].
        @return [Ok body_str] or [Error err]. *)
    method body_string = Response.body_string res

    (** Copies the binary response body as [bytes].
        @return [Ok body_bytes] or [Error err]. *)
    method body_bytes = Response.body_bytes res

    (** Materializes an immutable [Response.snapshot].
        @return [Ok snapshot] or [Error err]. *)
    method to_snapshot = Response.to_snapshot res
  end

(** Object-oriented wrapper around an [Event_loop.t] reactor.
    @param initial_loop Underlying [Event_loop.t] handle. *)
class event_loop_obj (initial_loop : Event_loop.t) =
  object
    (** Inherits uniform [resource_base] lifecycle contract. *)
    inherit resource_base

    (** Backing functional [Event_loop.t] handle. *)
    val loop = initial_loop

    (** Touches [initialized] to link base lifecycle state. *)
    initializer ignore (Sys.opaque_identity initialized)

    (** Checks whether this event loop is closed.
        @return [true] when closed. *)
    method is_closed = Event_loop.is_closed loop

    (** Closes the underlying [Event_loop.t] handle.
        @return [Ok ()] or [Error err]. *)
    method close = Event_loop.close loop

    (** Accesses the underlying functional [Event_loop.t] handle.
        @return Wrapped [Event_loop.t]. *)
    method raw_handle = loop

    (** Queries the active [Event_loop.Backend.t].
        @return [Ok backend] or [Error err]. *)
    method backend = Event_loop.get_backend loop

    (** Runs the event loop until idle or stopped.
        @return [Ok ()] or [Error err]. *)
    method run = Event_loop.run loop

    (** Executes a single non-blocking tick.
        @return [Ok ()] or [Error err]. *)
    method tick = Event_loop.tick loop

    (** Signals the event loop to stop.
        @return [Ok ()] or [Error err]. *)
    method stop = Event_loop.stop loop

    (** Wakes the event loop from another thread/domain.
        @return [Ok ()] or [Error err]. *)
    method wakeup = Event_loop.wakeup loop

    (** Schedules a one-shot timer.
        @param timeout Timeout duration in milliseconds.
        @param cb Callback `(Timer_id.t -> (unit, Error.t) result)`.
        @return [Ok timer_id] or [Error err]. *)
    method add_timer ~timeout cb = Event_loop.add_timer ~timeout cb loop

    (** Cancels [timer_id] on the event loop.
        @param timer_id Scheduled timer identifier.
        @return [Ok ()] or [Error err]. *)
    method cancel_timer timer_id = Event_loop.cancel_timer timer_id loop
  end

(** Object-oriented wrapper around a domain-affine [Client.t].
    @param initial_cli Underlying [Client.t] handle. *)
class client_obj (initial_cli : Client.t) =
  object
    (** Inherits uniform [resource_base] lifecycle contract. *)
    inherit resource_base

    (** Backing functional [Client.t] handle. *)
    val cli = initial_cli

    (** Touches [initialized] to link base lifecycle state. *)
    initializer ignore (Sys.opaque_identity initialized)

    (** Checks whether this client is closed.
        @return [true] when closed. *)
    method is_closed = Client.is_closed cli

    (** Closes the underlying [Client.t] handle.
        @return [Ok ()] or [Error err]. *)
    method close = Client.close cli

    (** Accesses the underlying functional [Client.t] handle.
        @return Wrapped [Client.t]. *)
    method raw_handle = cli

    (** Queries the configured optional [base_url].
        @return [Ok base_url_opt] or [Error err]. *)
    method base_url = Client.base_url cli

    (** Updates or clears [base_url].
        @param url_opt Optional base URL (`None` clears).
        @return [Ok ()] or [Error err]. *)
    method set_base_url url_opt = Client.set_base_url url_opt cli

    (** Attaches or detaches an [event_loop_obj].
        @param loop_opt Optional [event_loop_obj].
        @return [Ok ()] or [Error err]. *)
    method attach_loop (loop_opt : event_loop_obj option) =
      let raw_opt = Option.map (fun (lo : event_loop_obj) -> lo#raw_handle) loop_opt in
      Client.attach_loop raw_opt cli

    (** Executes [req_obj] and returns a wrapped [response_obj].
        @param req_obj Request object to dispatch.
        @return [Ok response_obj] or [Error err]. *)
    method send_obj (req_obj : request_obj) =
      let+ res = Client.send req_obj#raw_handle cli in
      new response_obj res

    (** Performs an HTTP `GET` returning an immutable [Response.snapshot].
        @param headers Optional request headers.
        @param cancel_token Optional cancellation token.
        @param url Target URL.
        @return [Ok snapshot] or [Error err]. *)
    method get ?headers ?cancel_token url =
      Client.get ?headers ?cancel_token url cli

    (** Performs an HTTP `POST` returning an immutable [Response.snapshot].
        @param headers Optional request headers.
        @param body Optional binary payload.
        @param cancel_token Optional cancellation token.
        @param url Target URL.
        @return [Ok snapshot] or [Error err]. *)
    method post ?headers ?body ?cancel_token url =
      Client.post ?headers ?body ?cancel_token url cli
  end

(** Object-oriented WebSocket session binding a [Client.t] and [Request.t].
    @param initial_cli Hosting [Client.t] handle.
    @param initial_req Session [Request.t] handle. *)
class ws_session_obj (initial_cli : Client.t) (initial_req : Request.t) =
  object
    (** Inherits uniform [resource_base] lifecycle contract. *)
    inherit resource_base

    (** Hosting [Client.t] handle. *)
    val cli = initial_cli

    (** Session [Request.t] handle. *)
    val req = initial_req

    (** Touches [initialized] to link base lifecycle state. *)
    initializer ignore (Sys.opaque_identity initialized)

    (** Checks whether the underlying request session has been closed.
        @return [true] when closed. *)
    method is_closed = Request.is_closed req

    (** Frees WebSocket state and closes the session's [Request.t].
        @return [Ok ()] or [Error err]. *)
    method close =
      if Request.is_closed req then Ok ()
      else
        let r1 = Ws.free req in
        let r2 = Request.close req in
        Error.keep_first r1 r2

    (** Initializes WebSocket upgrade state on the session request.
        @param config Optional [Ws.Config.t].
        @param () Unit argument.
        @return [Ok ()] or [Error err]. *)
    method init ?config () = Ws.init ?config req

    (** Runs a blocking WebSocket frame read loop.
        @param cancel_token Optional [Cancel_token.t].
        @param handlers WebSocket [Ws.Handlers.t] bundle.
        @param () Unit argument.
        @return [Ok ()] or [Error err]. *)
    method sync_read_loop ?cancel_token ~handlers () =
      Ws.sync_read_loop ?cancel_token ~handlers cli req

    (** Sends a UTF-8 `Text` frame synchronously.
        @param text UTF-8 text payload.
        @return [Ok ()] or [Error err]. *)
    method send_text text = Ws.send_text text req

    (** Sends a `Binary` frame synchronously.
        @param payload Binary [Payload.t].
        @return [Ok ()] or [Error err]. *)
    method send_binary payload = Ws.send_binary payload req

    (** Sends an RFC 6455 `Close` control frame.
        @param status_code Optional RFC 6455 close code.
        @param () Unit argument.
        @return [Ok ()] or [Error err]. *)
    method close_frame ?status_code () = Ws.close_frame ?status_code req
  end

(** Object-oriented Server-Sent Events session binding a [Client.t] and
    [Request.t].
    @param initial_cli Hosting [Client.t] handle.
    @param initial_req Session [Request.t] handle. *)
class sse_session_obj (initial_cli : Client.t) (initial_req : Request.t) =
  object
    (** Inherits uniform [resource_base] lifecycle contract. *)
    inherit resource_base

    (** Hosting [Client.t] handle. *)
    val cli = initial_cli

    (** Session [Request.t] handle. *)
    val req = initial_req

    (** Touches [initialized] to link base lifecycle state. *)
    initializer ignore (Sys.opaque_identity initialized)

    (** Checks whether the underlying request session has been closed.
        @return [true] when closed. *)
    method is_closed = Request.is_closed req

    (** Frees SSE stream state and closes the session's [Request.t].
        @return [Ok ()] or [Error err]. *)
    method close =
      if Request.is_closed req then Ok ()
      else
        let r1 = Sse.free req in
        let r2 = Request.close req in
        Error.keep_first r1 r2

    (** Initializes SSE headers and reconnection state on the session request.
        @param config Optional [Sse.Config.t].
        @param () Unit argument.
        @return [Ok ()] or [Error err]. *)
    method init ?config () = Sse.init ?config req

    (** Runs a blocking SSE event read loop.
        @param cancel_token Optional [Cancel_token.t].
        @param handlers SSE [Sse.Handlers.t] bundle.
        @param () Unit argument.
        @return [Ok ()] or [Error err]. *)
    method sync_read_loop ?cancel_token ~handlers () =
      Sse.sync_read_loop ?cancel_token ~handlers cli req

    (** Registers asynchronous SSE handlers on the client's [Event_loop.t].
        @param handlers SSE [Sse.Handlers.t] bundle.
        @return [Ok ()] or [Error err]. *)
    method async_register ~handlers = Sse.async_register ~handlers cli req
  end
