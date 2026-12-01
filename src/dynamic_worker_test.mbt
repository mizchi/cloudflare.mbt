///|
extern "js" fn dynamic_worker_env() -> @cloudflare.CloudflareEnv =
  #| () => ({ LOADER: {
  #|   get(id, callback) {
  #|     globalThis.__dynamic_worker_id = id;
  #|     globalThis.__dynamic_worker_code = callback();
  #|     return { getDurableObjectClass: name => ({ name }) };
  #|   },
  #| } })

///|
extern "js" fn dynamic_worker_state() -> @cloudflare.DurableObjectState =
  #| () => ({ facets: {
  #|   get(name, callback) {
  #|     globalThis.__facet_name = name;
  #|     globalThis.__facet_startup = callback();
  #|     return { fetch: async () => new Response("ok") };
  #|   },
  #|   abort(name) { globalThis.__facet_aborted = name; },
  #|   delete(name) { globalThis.__facet_deleted = name; },
  #| } })

///|
extern "js" fn dynamic_worker_observed(key : String) -> String =
  #| key => String(globalThis[key] ?? "")

///|
test "dynamic Worker loader and isolated facet bindings" {
  let loader = dynamic_worker_env().get_worker_loader("LOADER").unwrap()
  let worker = loader.get("tenant:app:v1", fn() -> @core.Any {
    @core.any("code")
  })
  assert_eq(dynamic_worker_observed("__dynamic_worker_id"), "tenant:app:v1")
  assert_eq(worker.get_durable_object_class("App")["name"].cast(), "App")
  let facets = dynamic_worker_state().facets()
  let _ = facets.get("app", fn() -> @core.Any { @core.any("startup") })
  assert_eq(dynamic_worker_observed("__facet_name"), "app")
  facets.abort("app", @core.any("replace"))
  facets.delete("app")
  assert_eq(dynamic_worker_observed("__facet_aborted"), "app")
  assert_eq(dynamic_worker_observed("__facet_deleted"), "app")
}
