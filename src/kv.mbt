// Cloudflare KV Namespace bindings

///|
#external
pub type KVNamespace

///|
pub fn KVNamespace::as_any(self : KVNamespace) -> @core.Any = "%identity"

///|
extern "js" fn KVNamespace::get_impl(
  self : Self,
  key : String,
) -> @js_async.Promise[String?] =
  #| async (self, key) => {
  #|   const result = await self.get(key);
  #|   return result === null ? undefined : result;
  #| }

///|
extern "js" fn KVNamespace::get_with_options_impl(
  self : Self,
  key : String,
  options : @core.Any,
) -> @js_async.Promise[String?] =
  #| async (self, key, options) => {
  #|   const result = await self.get(key, options);
  #|   return result === null ? undefined : result;
  #| }

///|
/// Get a value from KV store
/// Returns null if key doesn't exist
pub async fn KVNamespace::get(
  self : Self,
  key : String,
  type_? : String,
  cacheTtl? : Int32,
) -> String? {
  let options = if type_ is None && cacheTtl is None {
    None
  } else {
    let entries : Array[(String, @core.Any)] = []
    if type_ is Some(v) {
      entries.push(("type", @core.any(v)))
    }
    if cacheTtl is Some(v) {
      entries.push(("cacheTtl", @core.any(v)))
    }
    Some(@core.from_entries(entries))
  }
  match options {
    None => self.get_impl(key).wait()
    Some(value) => self.get_with_options_impl(key, value).wait()
  }
}

///|
/// Get a value as ArrayBuffer
pub async fn KVNamespace::get_array_buffer(
  self : Self,
  key : String,
) -> @core.Any? {
  let opts_js = @core.from_entries([("type", @core.any("arrayBuffer"))])
  let promise : @js_async.Promise[@core.Nullish[@core.Any]] = self
    .as_any()
    ._call("get", [@core.any(key), @core.any(opts_js)])
    .cast()
  promise.wait().to_option()
}

///|
/// Get a value as JSON
pub async fn KVNamespace::get_json(self : Self, key : String) -> @core.Any? {
  let opts_js = @core.from_entries([("type", @core.any("json"))])
  let promise : @js_async.Promise[@core.Nullish[@core.Any]] = self
    .as_any()
    ._call("get", [@core.any(key), @core.any(opts_js)])
    .cast()
  promise.wait().to_option()
}

///|
/// Get a value as stream
pub async fn KVNamespace::get_stream(self : Self, key : String) -> @core.Any? {
  let opts_js = @core.from_entries([("type", @core.any("stream"))])
  let promise : @js_async.Promise[@core.Nullish[@core.Any]] = self
    .as_any()
    ._call("get", [@core.any(key), @core.any(opts_js)])
    .cast()
  promise.wait().to_option()
}

///|
/// Get value with metadata
pub async fn KVNamespace::get_with_metadata(
  self : Self,
  key : String,
  type_? : String,
  cacheTtl? : Int32,
) -> KVValueWithMetadata {
  let entries : Array[(String, @core.Any)] = []
  entries.push(("type", @core.any(type_.unwrap_or("text"))))
  if cacheTtl is Some(v) {
    entries.push(("cacheTtl", @core.any(v)))
  }
  let opts_js = @core.from_entries(entries)
  let promise : @js_async.Promise[@core.Any] = self
    .as_any()
    ._call("getWithMetadata", [@core.any(key), @core.any(opts_js)])
    .cast()
  let result = promise.wait()
  {
    value: @core.identity_option(result["value"]),
    metadata: @core.identity_option(result["metadata"]),
  }
}

///|
/// Put a value into KV store
pub async fn KVNamespace::put(
  self : Self,
  key : String,
  value : String,
  expiration? : Int32,
  expirationTtl? : Int32,
  metadata? : @core.Any,
) -> Unit {
  let promise : @js_async.Promise[Unit] = if expiration is None &&
    expirationTtl is None &&
    metadata is None {
    self.as_any()._call("put", [@core.any(key), @core.any(value)]).cast()
  } else {
    let entries : Array[(String, @core.Any)] = []
    if expiration is Some(v) {
      entries.push(("expiration", @core.any(v)))
    }
    if expirationTtl is Some(v) {
      entries.push(("expirationTtl", @core.any(v)))
    }
    if metadata is Some(v) {
      entries.push(("metadata", @core.any(v)))
    }
    let opts = @core.from_entries(entries)
    self
    .as_any()
    ._call("put", [@core.any(key), @core.any(value), @core.any(opts)])
    .cast()
  }
  promise.wait()
}

///|
/// Put a value with metadata
pub async fn KVNamespace::put_with_metadata(
  self : Self,
  key : String,
  value : String,
  metadata : @core.Any,
) -> Unit {
  let opts_js = @core.from_entries([("metadata", @core.any(metadata))])
  let promise : @js_async.Promise[Unit] = self
    .as_any()
    ._call("put", [@core.any(key), @core.any(value), @core.any(opts_js)])
    .cast()
  promise.wait()
}

///|
/// Delete a key from KV store
pub async fn KVNamespace::delete(self : Self, key : String) -> Unit {
  let promise : @js_async.Promise[Unit] = self
    .as_any()
    ._call("delete", [@core.any(key)])
    .cast()
  promise.wait()
}

///|
/// List keys in the KV namespace
pub async fn KVNamespace::list(
  self : Self,
  prefix? : String,
  limit? : Int32,
  cursor? : String,
) -> KVListResult {
  let promise : @js_async.Promise[@core.Any] = if prefix is None &&
    limit is None &&
    cursor is None {
    self.as_any()._call("list", []).cast()
  } else {
    let entries : Array[(String, @core.Any)] = []
    if prefix is Some(v) {
      entries.push(("prefix", @core.any(v)))
    }
    if limit is Some(v) {
      entries.push(("limit", @core.any(v)))
    }
    if cursor is Some(v) {
      entries.push(("cursor", @core.any(v)))
    }
    let opts = @core.from_entries(entries)
    self.as_any()._call("list", [@core.any(opts)]).cast()
  }
  let result = promise.wait()
  {
    keys: @core.array_from(result["keys"]).map(fn(key) {
      {
        name: key["name"].cast(),
        expiration: @core.identity_option(key["expiration"]),
        metadata: @core.identity_option(key["metadata"]),
      }
    }),
    list_complete: result["list_complete"].cast(),
    cursor: @core.identity_option(result["cursor"]),
  }
}

///|
/// Result of KV list operation
pub(all) struct KVListResult {
  keys : Array[KVKey]
  list_complete : Bool // Note: JS uses 'list_complete' not 'listComplete'
  cursor : String?
}

///|
pub fn KVListResult::as_any(self : KVListResult) -> @core.Any {
  let keys = self.keys.map(KVKey::as_any)
  let result = @core.from_entries([
    ("keys", @core.any(FixedArray::from_array(keys[:]))),
    ("list_complete", @core.any(self.list_complete)),
  ])
  if self.cursor is Some(cursor) {
    result["cursor"] = @core.any(cursor)
  }
  result
}

///|
/// Key information in list result
pub(all) struct KVKey {
  name : String
  expiration : Int32?
  metadata : @core.Any?
}

///|
pub fn KVKey::as_any(self : KVKey) -> @core.Any {
  let result = @core.from_entries([("name", @core.any(self.name))])
  if self.expiration is Some(expiration) {
    result["expiration"] = @core.any(expiration)
  }
  if self.metadata is Some(metadata) {
    result["metadata"] = metadata
  }
  result
}

///|
/// Value with metadata from getWithMetadata
pub(all) struct KVValueWithMetadata {
  value : @core.Any?
  metadata : @core.Any?
}

///|
pub fn KVValueWithMetadata::as_any(self : KVValueWithMetadata) -> @core.Any {
  @core.from_entries([
    ("value", self.value.unwrap_or(@core.null())),
    ("metadata", self.metadata.unwrap_or(@core.null())),
  ])
}
