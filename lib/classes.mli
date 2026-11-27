(** Strongly-typed object-oriented class layer wrapping core HTTP, streaming,
    and event-loop handles with uniform [closable] lifecycle semantics. *)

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
class virtual resource_base : object
  (** Checks whether the underlying C resource has been closed.
      @return [true] when closed, [false] when open. *)
  method virtual is_closed : bool

  (** Idempotently closes and releases the underlying C resource.
      @return [Ok ()] or [Error err]. *)
  method virtual close : (unit, Error.t) result
end

(** Object-oriented wrapper around a validated [Headers.t] collection. *)
class headers_obj :
  Headers.t ->
  object
    (** Inherits uniform [resource_base] lifecycle contract. *)
    inherit resource_base

    (** Checks whether this headers collection is closed.
        @return [true] when closed. *)
    method is_closed : bool

    (** Closes the underlying [Headers.t] handle.
        @return [Ok ()] or [Error err]. *)
    method close : (unit, Error.t) result

    (** Accesses the underlying functional [Headers.t] handle.
        @return Wrapped [Headers.t]. *)
    method raw_handle : Headers.t

    (** Appends a validated [(name, value)] header pair.
        @param name Validated [Types.Header_name.t].
        @param value Header value string.
        @return [Ok ()] or [Error err]. *)
    method add : Types.Header_name.t -> string -> (unit, Error.t) result

    (** Validates a raw header [key] and appends [(key, value)].
        @param key Raw header key string.
        @param value Header value string.
        @return [Ok ()] or [Error err]. *)
    method add_raw : string -> string -> (unit, Error.t) result

    (** Looks up [name] case-insensitively.
        @param name Validated header field name.
        @return [Ok (Some v)], [Ok None], or [Error err]. *)
    method get : Types.Header_name.t -> (string option, Error.t) result

    (** Removes all headers matching [name].
        @param name Validated header field name.
        @return [Ok ()] or [Error err]. *)
    method remove : Types.Header_name.t -> (unit, Error.t) result

    (** Queries the number of stored headers.
        @return [Ok count] or [Error err]. *)
    method count : (int, Error.t) result

    (** Materializes all headers as an association list.
        @return [Ok pairs] or [Error err]. *)
    method to_list : ((string * string) list, Error.t) result
  end

(** Object-oriented wrapper around an RFC 6265 [Cookie_jar.t]. *)
class cookie_jar_obj :
  Cookie_jar.t ->
  object
    (** Inherits uniform [resource_base] lifecycle contract. *)
    inherit resource_base

    (** Checks whether this cookie jar is closed.
        @return [true] when closed. *)
    method is_closed : bool

    (** Closes the underlying [Cookie_jar.t] handle.
        @return [Ok ()] or [Error err]. *)
    method close : (unit, Error.t) result

    (** Accesses the underlying functional [Cookie_jar.t] handle.
        @return Wrapped [Cookie_jar.t]. *)
    method raw_handle : Cookie_jar.t

    (** Sets a [(name, value)] cookie entry.
        @param name Cookie name.
        @param value Cookie value.
        @return [Ok ()] or [Error err]. *)
    method set : string -> string -> (unit, Error.t) result

    (** Looks up a cookie value by [name].
        @param name Cookie name.
        @return [Ok (Some value)], [Ok None], or [Error err]. *)
    method get : string -> (string option, Error.t) result

    (** Parses a raw [Set-Cookie] header string into the jar.
        @param raw Raw [Set-Cookie] header value.
        @return [Ok ()] or [Error err]. *)
    method parse_set_cookie : string -> (unit, Error.t) result

    (** Builds an outgoing [Cookie] header string filtered for [?request_url].
        @param request_url Optional target request URL.
        @param () Unit argument.
        @return [Ok (Some header)], [Ok None], or [Error err]. *)
    method build_header : ?request_url:string -> unit -> (string option, Error.t) result

    (** Queries the number of stored cookies.
        @return [Ok count] or [Error err]. *)
    method count : (int, Error.t) result

    (** Materializes all stored [Cookie_jar.Cookie.t] records.
        @return [Ok cookies] or [Error err]. *)
    method cookies : (Cookie_jar.Cookie.t list, Error.t) result
  end

(** Object-oriented wrapper around an outgoing [Request.t]. *)
class request_obj :
  Request.t ->
  object
    (** Inherits uniform [resource_base] lifecycle contract. *)
    inherit resource_base

    (** Checks whether this request handle is closed.
        @return [true] when closed. *)
    method is_closed : bool

    (** Closes the underlying [Request.t] handle.
        @return [Ok ()] or [Error err]. *)
    method close : (unit, Error.t) result

    (** Accesses the underlying functional [Request.t] handle.
        @return Wrapped [Request.t]. *)
    method raw_handle : Request.t

    (** Reads the configured destination URL.
        @return [Ok url_opt] or [Error err]. *)
    method url : (string option, Error.t) result

    (** Updates the destination [url].
        @param url Destination URL string.
        @return [Ok ()] or [Error err]. *)
    method set_url : string -> (unit, Error.t) result

    (** Queries the configured [Types.Method.t].
        @return [Ok method_] or [Error err]. *)
    method method_ : (Types.Method.t, Error.t) result

    (** Updates the HTTP method [m].
        @param m Desired [Types.Method.t].
        @return [Ok ()] or [Error err]. *)
    method set_method : Types.Method.t -> (unit, Error.t) result

    (** Appends a validated [(name, value)] header.
        @param name Validated [Types.Header_name.t].
        @param value Header value string.
        @return [Ok ()] or [Error err]. *)
    method add_header : Types.Header_name.t -> string -> (unit, Error.t) result

    (** Looks up a request header by [name].
        @param name Validated [Types.Header_name.t].
        @return [Ok (Some v)], [Ok None], or [Error err]. *)
    method header : Types.Header_name.t -> (string option, Error.t) result

    (** Materializes all request headers.
        @return [Ok pairs] or [Error err]. *)
    method headers : ((string * string) list, Error.t) result

    (** Replaces the binary request body [payload].
        @param payload Binary [Payload.t].
        @return [Ok ()] or [Error err]. *)
    method set_body : Payload.t -> (unit, Error.t) result

    (** Queries the current body byte length.
        @return [Ok length] or [Error err]. *)
    method body_length : (int, Error.t) result
  end

(** Object-oriented wrapper around an incoming [Response.t]. *)
class response_obj :
  Response.t ->
  object
    (** Inherits uniform [resource_base] lifecycle contract. *)
    inherit resource_base

    (** Checks whether this response handle is closed.
        @return [true] when closed. *)
    method is_closed : bool

    (** Closes the underlying [Response.t] handle.
        @return [Ok ()] or [Error err]. *)
    method close : (unit, Error.t) result

    (** Accesses the underlying functional [Response.t] handle.
        @return Wrapped [Response.t]. *)
    method raw_handle : Response.t

    (** Queries the validated [Types.Status_code.t].
        @return [Ok status] or [Error err]. *)
    method status : (Types.Status_code.t, Error.t) result

    (** Checks whether status is `2xx` [Success].
        @return [Ok is_2xx] or [Error err]. *)
    method is_success : (bool, Error.t) result

    (** Looks up a response header by [name].
        @param name Validated [Types.Header_name.t].
        @return [Ok (Some v)], [Ok None], or [Error err]. *)
    method header : Types.Header_name.t -> (string option, Error.t) result

    (** Materializes all response headers.
        @return [Ok pairs] or [Error err]. *)
    method headers_list : ((string * string) list, Error.t) result

    (** Copies the binary response body as [string].
        @return [Ok body_str] or [Error err]. *)
    method body_string : (string, Error.t) result

    (** Copies the binary response body as [bytes].
        @return [Ok body_bytes] or [Error err]. *)
    method body_bytes : (bytes, Error.t) result

    (** Materializes an immutable [Response.snapshot].
        @return [Ok snapshot] or [Error err]. *)
    method to_snapshot : (Response.snapshot, Error.t) result
  end

(** Object-oriented wrapper around an [Event_loop.t] reactor. *)
class event_loop_obj :
  Event_loop.t ->
  object
    (** Inherits uniform [resource_base] lifecycle contract. *)
    inherit resource_base

    (** Checks whether this event loop is closed.
        @return [true] when closed. *)
    method is_closed : bool

    (** Closes the underlying [Event_loop.t] handle.
        @return [Ok ()] or [Error err]. *)
    method close : (unit, Error.t) result

    (** Accesses the underlying functional [Event_loop.t] handle.
        @return Wrapped [Event_loop.t]. *)
    method raw_handle : Event_loop.t

    (** Queries the active [Event_loop.Backend.t].
        @return [Ok backend] or [Error err]. *)
    method backend : (Event_loop.Backend.t, Error.t) result

    (** Runs the event loop until idle or stopped.
        @return [Ok ()] or [Error err]. *)
    method run : (unit, Error.t) result

    (** Executes a single non-blocking tick.
        @return [Ok ()] or [Error err]. *)
    method tick : (unit, Error.t) result

    (** Signals the event loop to stop.
        @return [Ok ()] or [Error err]. *)
    method stop : (unit, Error.t) result

    (** Wakes the event loop from another thread/domain.
        @return [Ok ()] or [Error err]. *)
    method wakeup : (unit, Error.t) result

    (** Schedules a one-shot timer.
        @param timeout Timeout duration in milliseconds.
        @param cb Callback `(Timer_id.t -> (unit, Error.t) result)`.
        @return [Ok timer_id] or [Error err]. *)
    method add_timer :
      timeout:Types.Timeout_ms.t ->
      (Event_loop.Timer_id.t -> (unit, Error.t) result) ->
      (Event_loop.Timer_id.t, Error.t) result

    (** Cancels [timer_id] on the event loop.
        @param timer_id Scheduled timer identifier.
        @return [Ok ()] or [Error err]. *)
    method cancel_timer : Event_loop.Timer_id.t -> (unit, Error.t) result
  end

(** Object-oriented wrapper around a domain-affine [Client.t]. *)
class client_obj :
  Client.t ->
  object
    (** Inherits uniform [resource_base] lifecycle contract. *)
    inherit resource_base

    (** Checks whether this client is closed.
        @return [true] when closed. *)
    method is_closed : bool

    (** Closes the underlying [Client.t] handle.
        @return [Ok ()] or [Error err]. *)
    method close : (unit, Error.t) result

    (** Accesses the underlying functional [Client.t] handle.
        @return Wrapped [Client.t]. *)
    method raw_handle : Client.t

    (** Queries the configured optional [base_url].
        @return [Ok base_url_opt] or [Error err]. *)
    method base_url : (string option, Error.t) result

    (** Updates or clears [base_url].
        @param url_opt Optional base URL (`None` clears).
        @return [Ok ()] or [Error err]. *)
    method set_base_url : string option -> (unit, Error.t) result

    (** Attaches or detaches an [event_loop_obj].
        @param loop_opt Optional [event_loop_obj].
        @return [Ok ()] or [Error err]. *)
    method attach_loop : event_loop_obj option -> (unit, Error.t) result

    (** Executes [req_obj] and returns a wrapped [response_obj].
        @param req_obj Request object to dispatch.
        @return [Ok response_obj] or [Error err]. *)
    method send_obj : request_obj -> (response_obj, Error.t) result

    (** Performs an HTTP `GET` returning an immutable [Response.snapshot].
        @param headers Optional request headers.
        @param cancel_token Optional cancellation token.
        @param url Target URL.
        @return [Ok snapshot] or [Error err]. *)
    method get :
      ?headers:(Types.Header_name.t * string) list ->
      ?cancel_token:Cancel_token.t ->
      string ->
      (Response.snapshot, Error.t) result

    (** Performs an HTTP `POST` returning an immutable [Response.snapshot].
        @param headers Optional request headers.
        @param body Optional binary payload.
        @param cancel_token Optional cancellation token.
        @param url Target URL.
        @return [Ok snapshot] or [Error err]. *)
    method post :
      ?headers:(Types.Header_name.t * string) list ->
      ?body:Payload.t ->
      ?cancel_token:Cancel_token.t ->
      string ->
      (Response.snapshot, Error.t) result
  end

(** Object-oriented WebSocket session binding a [Client.t] and [Request.t]. *)
class ws_session_obj :
  Client.t ->
  Request.t ->
  object
    (** Inherits uniform [resource_base] lifecycle contract. *)
    inherit resource_base

    (** Checks whether the underlying request session has been closed.
        @return [true] when closed. *)
    method is_closed : bool

    (** Frees WebSocket state and closes the session's [Request.t].
        @return [Ok ()] or [Error err]. *)
    method close : (unit, Error.t) result

    (** Initializes WebSocket upgrade state on the session request.
        @param config Optional [Ws.Config.t].
        @param () Unit argument.
        @return [Ok ()] or [Error err]. *)
    method init : ?config:Ws.Config.t -> unit -> (unit, Error.t) result

    (** Runs a blocking WebSocket frame read loop.
        @param cancel_token Optional [Cancel_token.t].
        @param handlers WebSocket [Ws.Handlers.t] bundle.
        @param () Unit argument.
        @return [Ok ()] or [Error err]. *)
    method sync_read_loop :
      ?cancel_token:Cancel_token.t ->
      handlers:Ws.Handlers.t ->
      unit ->
      (unit, Error.t) result

    (** Sends a UTF-8 `Text` frame synchronously.
        @param text UTF-8 text payload.
        @return [Ok ()] or [Error err]. *)
    method send_text : string -> (unit, Error.t) result

    (** Sends a `Binary` frame synchronously.
        @param payload Binary [Payload.t].
        @return [Ok ()] or [Error err]. *)
    method send_binary : Payload.t -> (unit, Error.t) result

    (** Sends an RFC 6455 `Close` control frame.
        @param status_code Optional RFC 6455 close code (default `1000`).
        @param () Unit argument.
        @return [Ok ()] or [Error err]. *)
    method close_frame : ?status_code:int -> unit -> (unit, Error.t) result
  end

(** Object-oriented Server-Sent Events session binding a [Client.t] and
    [Request.t]. *)
class sse_session_obj :
  Client.t ->
  Request.t ->
  object
    (** Inherits uniform [resource_base] lifecycle contract. *)
    inherit resource_base

    (** Checks whether the underlying request session has been closed.
        @return [true] when closed. *)
    method is_closed : bool

    (** Frees SSE stream state and closes the session's [Request.t].
        @return [Ok ()] or [Error err]. *)
    method close : (unit, Error.t) result

    (** Initializes SSE headers and reconnection state on the session request.
        @param config Optional [Sse.Config.t].
        @param () Unit argument.
        @return [Ok ()] or [Error err]. *)
    method init : ?config:Sse.Config.t -> unit -> (unit, Error.t) result

    (** Runs a blocking SSE event read loop.
        @param cancel_token Optional [Cancel_token.t].
        @param handlers SSE [Sse.Handlers.t] bundle.
        @param () Unit argument.
        @return [Ok ()] or [Error err]. *)
    method sync_read_loop :
      ?cancel_token:Cancel_token.t ->
      handlers:Sse.Handlers.t ->
      unit ->
      (unit, Error.t) result

    (** Registers asynchronous SSE handlers on the client's [Event_loop.t].
        @param handlers SSE [Sse.Handlers.t] bundle.
        @return [Ok ()] or [Error err]. *)
    method async_register : handlers:Sse.Handlers.t -> (unit, Error.t) result
  end
