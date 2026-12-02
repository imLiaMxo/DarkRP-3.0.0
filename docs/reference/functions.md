# Function reference

Every public function of the kernel and of each service, generated from the source. Kernel namespaces come first, then services in alphabetical order.

The realm says where the function exists. A function listed as *Shared, Server* is defined in a shared file and extended in a server one. The guides describe what the common ones do; for anything else the file column points at the implementation.

Reach a service as `DarkRP.<Name>`, or with `DarkRP.Services:Get("<Name>")` when its module may be disabled.

## DarkRP

| Function | Realm | Defined in |
| --- | --- | --- |
| `DarkRP.Include(path, realm)` | Shared | `gamemode/core/sh_bootstrap.lua` |
| `DarkRP.L(key, ...)` | Shared | `gamemode/core/foundation/sh_lang.lua` |
| `DarkRP.RealmOf(path)` | Shared | `gamemode/core/sh_bootstrap.lua` |

## MODULE

The object returned by `DarkRP.Modules:Get(id)`. Everything registered through it is cleaned up when the module reloads.

| Function | Realm | Defined in |
| --- | --- | --- |
| `MODULE:Cleanup()` | Shared | `gamemode/core/modules/sh_module.lua` |
| `MODULE:Command(name, definition)` | Shared | `gamemode/core/modules/sh_module.lua` |
| `MODULE:Config(key, definition)` | Shared | `gamemode/core/modules/sh_module.lua` |
| `MODULE:Debug(message, ...)` | Shared | `gamemode/core/modules/sh_module.lua` |
| `MODULE:Describe(manifest, path, builtin)` | Shared | `gamemode/core/modules/sh_module.lua` |
| `MODULE:Error(message, ...)` | Shared | `gamemode/core/modules/sh_module.lua` |
| `MODULE:Hook(event, id, callback)` | Shared | `gamemode/core/modules/sh_module.lua` |
| `MODULE:Identifier(id)` | Shared | `gamemode/core/modules/sh_module.lua` |
| `MODULE:Info(message, ...)` | Shared | `gamemode/core/modules/sh_module.lua` |
| `MODULE:IsLoaded()` | Shared | `gamemode/core/modules/sh_module.lua` |
| `MODULE:Migration(version, run)` | Shared | `gamemode/core/modules/sh_module.lua` |
| `MODULE.New(id)` | Shared | `gamemode/core/modules/sh_module.lua` |
| `MODULE:Off(event, id)` | Shared | `gamemode/core/modules/sh_module.lua` |
| `MODULE:On(event, id, callback, priority)` | Shared | `gamemode/core/modules/sh_module.lua` |
| `MODULE:OnUnload(callback)` | Shared | `gamemode/core/modules/sh_module.lua` |
| `MODULE:Once(event, id, callback, priority)` | Shared | `gamemode/core/modules/sh_module.lua` |
| `MODULE:Permission(node, definition)` | Shared | `gamemode/core/modules/sh_module.lua` |
| `MODULE:Phrases(language, phrases)` | Shared | `gamemode/core/modules/sh_module.lua` |
| `MODULE:Receive(name, callback)` | Shared | `gamemode/core/modules/sh_module.lua` |
| `MODULE:RemoveTimer(id)` | Shared | `gamemode/core/modules/sh_module.lua` |
| `MODULE:Service(name, version)` | Shared | `gamemode/core/modules/sh_module.lua` |
| `MODULE:Table(name, definition)` | Shared | `gamemode/core/modules/sh_module.lua` |
| `MODULE:Timer(id, delay, repetitions, callback)` | Shared | `gamemode/core/modules/sh_module.lua` |
| `MODULE:Unhook(event, id)` | Shared | `gamemode/core/modules/sh_module.lua` |
| `MODULE:Var(name, definition)` | Shared | `gamemode/core/modules/sh_module.lua` |
| `MODULE:Warn(message, ...)` | Shared | `gamemode/core/modules/sh_module.lua` |

## DarkRP.Events

| Function | Realm | Defined in |
| --- | --- | --- |
| `Events:Count(event)` | Shared | `gamemode/core/foundation/sh_events.lua` |
| `Events:Describe(event, description)` | Shared | `gamemode/core/foundation/sh_events.lua` |
| `Events:Emit(event, ...)` | Shared | `gamemode/core/foundation/sh_events.lua` |
| `Events:Off(event, id)` | Shared | `gamemode/core/foundation/sh_events.lua` |
| `Events:OffOwner(owner)` | Shared | `gamemode/core/foundation/sh_events.lua` |
| `Events:On(event, id, callback, options)` | Shared | `gamemode/core/foundation/sh_events.lua` |
| `Events:Once(event, id, callback, options)` | Shared | `gamemode/core/foundation/sh_events.lua` |
| `Events:Query(event, ...)` | Shared | `gamemode/core/foundation/sh_events.lua` |
| `Events:Reduce(event, value, ...)` | Shared | `gamemode/core/foundation/sh_events.lua` |
| `Events:Trace(event)` | Shared | `gamemode/core/foundation/sh_events.lua` |

## DarkRP.Services

| Function | Realm | Defined in |
| --- | --- | --- |
| `Services:Get(name)` | Shared | `gamemode/core/foundation/sh_services.lua` |
| `Services:Has(name, range)` | Shared | `gamemode/core/foundation/sh_services.lua` |
| `Services:List()` | Shared | `gamemode/core/foundation/sh_services.lua` |
| `Services:Provide(name, options)` | Shared | `gamemode/core/foundation/sh_services.lua` |
| `Services:Remove(name)` | Shared | `gamemode/core/foundation/sh_services.lua` |
| `Services:RemoveOwner(owner)` | Shared | `gamemode/core/foundation/sh_services.lua` |
| `Services:Replace(name, service, options)` | Shared | `gamemode/core/foundation/sh_services.lua` |
| `Services:Require(name, range)` | Shared | `gamemode/core/foundation/sh_services.lua` |
| `Services:Unwrap(name, method)` | Shared | `gamemode/core/foundation/sh_services.lua` |
| `Services:VersionOf(name)` | Shared | `gamemode/core/foundation/sh_services.lua` |
| `Services:Wrap(name, method, wrapper)` | Shared | `gamemode/core/foundation/sh_services.lua` |

## DarkRP.Config

| Function | Realm | Defined in |
| --- | --- | --- |
| `Config:Announce(key, value, previous, options)` | Shared | `gamemode/core/config/sh_config.lua` |
| `Config:Bind(key, id, callback)` | Shared | `gamemode/core/config/sh_config.lua` |
| `Config.CodecFor(kind)` | Shared | `gamemode/core/config/sh_config.lua` |
| `Config:Define(key, definition)` | Shared | `gamemode/core/config/sh_config.lua` |
| `Config:Forget(key)` | Server | `gamemode/core/config/sv_config.lua` |
| `Config:Get(key)` | Shared | `gamemode/core/config/sh_config.lua` |
| `Config:GetDefinition(key)` | Shared | `gamemode/core/config/sh_config.lua` |
| `Config.IsType(kind)` | Shared | `gamemode/core/config/sh_config.lua` |
| `Config:Keys()` | Shared | `gamemode/core/config/sh_config.lua` |
| `Config:LoadPersisted(done)` | Server | `gamemode/core/config/sv_config.lua` |
| `Config.Normalize(definition, value)` | Shared | `gamemode/core/config/sh_config.lua` |
| `Config:Parse(key, text)` | Shared | `gamemode/core/config/sh_config.lua` |
| `Config:ReportPending()` | Shared | `gamemode/core/config/sh_config.lua` |
| `Config:Reset(key, options)` | Shared | `gamemode/core/config/sh_config.lua` |
| `Config:Set(key, value, options)` | Shared | `gamemode/core/config/sh_config.lua` |
| `Config:SetMany(values, options)` | Shared | `gamemode/core/config/sh_config.lua` |
| `Config:Unwatch(key, id)` | Shared | `gamemode/core/config/sh_config.lua` |
| `Config:Watch(key, id, callback)` | Shared | `gamemode/core/config/sh_config.lua` |

## DarkRP.Net

| Function | Realm | Defined in |
| --- | --- | --- |
| `Net:AcceptSequence(ply, message)` | Server | `gamemode/core/net/sv_net.lua` |
| `Net.Array(codec, maxCount)` | Shared | `gamemode/core/net/sh_codecs.lua` |
| `Net:Attach(message)` | Client, Server | `gamemode/core/net/cl_net.lua` |
| `Net:Begin(name, ...)` | Server | `gamemode/core/net/sv_net.lua` |
| `Net:Broadcast(name, ...)` | Server | `gamemode/core/net/sv_net.lua` |
| `Net.Consume(bucket, now, burst, refill)` | Shared | `gamemode/core/net/sh_net.lua` |
| `Net.Custom(write, read)` | Shared | `gamemode/core/net/sh_codecs.lua` |
| `Net:Define(name, definition)` | Shared | `gamemode/core/net/sh_net.lua` |
| `Net:Dispatch(message, length, ply)` | Server | `gamemode/core/net/sv_net.lua` |
| `Net.Enum(options)` | Shared | `gamemode/core/net/sh_codecs.lua` |
| `Net:Forget(name)` | Shared | `gamemode/core/net/sh_net.lua` |
| `Net:Get(name)` | Shared | `gamemode/core/net/sh_net.lua` |
| `Net.Int(bits)` | Shared | `gamemode/core/net/sh_codecs.lua` |
| `Net:Intern(name)` | Shared | `gamemode/core/net/sh_codecs.lua` |
| `Net:IsReady(ply)` | Server | `gamemode/core/net/sv_net.lua` |
| `Net.Optional(codec)` | Shared | `gamemode/core/net/sh_codecs.lua` |
| `Net:Read(message)` | Shared | `gamemode/core/net/sh_net.lua` |
| `Net:Receive(name, handler)` | Shared | `gamemode/core/net/sh_net.lua` |
| `Net:Send(name, target, ...)` | Server | `gamemode/core/net/sv_net.lua` |
| `Net:SendOmit(name, excluded, ...)` | Server | `gamemode/core/net/sv_net.lua` |
| `Net:SendPVS(name, position, ...)` | Server | `gamemode/core/net/sv_net.lua` |
| `Net:SendToServer(name, ...)` | Client | `gamemode/core/net/cl_net.lua` |
| `Net:SetReady(ply, ready)` | Server | `gamemode/core/net/sv_net.lua` |
| `Net.String(maxLength)` | Shared | `gamemode/core/net/sh_codecs.lua` |
| `Net.Struct(fields)` | Shared | `gamemode/core/net/sh_codecs.lua` |
| `Net:Throttle(ply, message)` | Server | `gamemode/core/net/sv_net.lua` |
| `Net.UInt(bits)` | Shared | `gamemode/core/net/sh_codecs.lua` |
| `Net:Violation(ply, message, reason, weight)` | Server | `gamemode/core/net/sv_net.lua` |
| `Net:Write(message, ...)` | Shared | `gamemode/core/net/sh_net.lua` |

## DarkRP.Vars

| Function | Realm | Defined in |
| --- | --- | --- |
| `Vars:Announce(ply, name, value, previous)` | Shared | `gamemode/core/state/sh_vars.lua` |
| `Vars:Define(name, definition)` | Shared | `gamemode/core/state/sh_vars.lua` |
| `Vars:Get(ply, name)` | Shared | `gamemode/core/state/sh_vars.lua` |
| `Vars:Publish(ply, definition, entry)` | Server | `gamemode/core/state/sv_vars.lua` |
| `Vars:PublishUnset(ply, definition, index)` | Server | `gamemode/core/state/sv_vars.lua` |
| `Vars:Set(ply, name, value)` | Server | `gamemode/core/state/sv_vars.lua` |
| `Vars:Store(index, name, value)` | Shared | `gamemode/core/state/sh_vars.lua` |
| `Vars:Sync(recipient)` | Server | `gamemode/core/state/sv_vars.lua` |
| `Vars:Unwatch(name, id)` | Shared | `gamemode/core/state/sh_vars.lua` |
| `Vars:Watch(name, id, callback)` | Shared | `gamemode/core/state/sh_vars.lua` |

## DarkRP.Database

| Function | Realm | Defined in |
| --- | --- | --- |
| `Database:AfterFlush()` | Server | `gamemode/core/database/sv_batch.lua` |
| `Database:ApplyMigration(migration, done)` | Server | `gamemode/core/database/sv_schema.lua` |
| `Database:ColumnList(definition)` | Server | `gamemode/core/database/sv_query.lua` |
| `Database:ColumnSql(column)` | Server | `gamemode/core/database/sv_schema.lua` |
| `Database:Compile(ops)` | Server | `gamemode/core/database/sv_batch.lua` |
| `Database:Configure(settings)` | Server | `gamemode/core/database/sv_database.lua` |
| `Database:Connect()` | Server | `gamemode/core/database/sv_database.lua` |
| `Database:Count(tableName, where, onSuccess, onError)` | Server | `gamemode/core/database/sv_query.lua` |
| `Database:CreateTableSql(definition)` | Server | `gamemode/core/database/sv_schema.lua` |
| `Database:Decode(tableName, rows)` | Server | `gamemode/core/database/sv_query.lua` |
| `Database:DefineTable(name, definition)` | Server | `gamemode/core/database/sv_schema.lua` |
| `Database:Delete(tableName, where, onSuccess, onError)` | Server | `gamemode/core/database/sv_query.lua` |
| `Database:DeleteSql(tableName, where)` | Server | `gamemode/core/database/sv_query.lua` |
| `Database:Dialect()` | Server | `gamemode/core/database/sv_database.lua` |
| `Database:DropWrite(op, message)` | Server | `gamemode/core/database/sv_batch.lua` |
| `Database:Enqueue(op, key)` | Server | `gamemode/core/database/sv_batch.lua` |
| `Database:Execute(statement, onSuccess, onError)` | Server | `gamemode/core/database/sv_database.lua` |
| `Database:ExistingColumns(tableName, callback)` | Server | `gamemode/core/database/sv_schema.lua` |
| `Database:ExistingIndexes(tableName, callback)` | Server | `gamemode/core/database/sv_schema.lua` |
| `Database:Fail(statement, message)` | Server | `gamemode/core/database/sv_database.lua` |
| `Database:First(tableName, options, onSuccess, onError)` | Server | `gamemode/core/database/sv_query.lua` |
| `Database:Flush(done)` | Server | `gamemode/core/database/sv_batch.lua` |
| `Database:FlushFailed(ops, message)` | Server | `gamemode/core/database/sv_batch.lua` |
| `Database:Format(query, params)` | Server | `gamemode/core/database/sv_database.lua` |
| `Database:GetTable(name)` | Server | `gamemode/core/database/sv_schema.lua` |
| `Database:Insert(tableName, row, onSuccess, onError)` | Server | `gamemode/core/database/sv_query.lua` |
| `Database:InsertSql(tableName, row)` | Server | `gamemode/core/database/sv_query.lua` |
| `Database:IsReady()` | Server | `gamemode/core/database/sv_database.lua` |
| `Database:KeepForRetry(retry, streak)` | Server | `gamemode/core/database/sv_batch.lua` |
| `Database:Literal(value)` | Server | `gamemode/core/database/sv_database.lua` |
| `Database:Migration(owner, version, run)` | Server | `gamemode/core/database/sv_schema.lua` |
| `Database:NextId()` | Server | `gamemode/core/database/sv_database.lua` |
| `Database:OnReady(callback)` | Server | `gamemode/core/database/sv_database.lua` |
| `Database:PendingWrites()` | Server | `gamemode/core/database/sv_batch.lua` |
| `Database:Prepare()` | Server | `gamemode/core/database/sv_database.lua` |
| `Database:Query(query, params, onSuccess, onError)` | Server | `gamemode/core/database/sv_database.lua` |
| `Database:QueueDelete(tableName, where)` | Server | `gamemode/core/database/sv_batch.lua` |
| `Database:QueueInsert(tableName, row)` | Server | `gamemode/core/database/sv_batch.lua` |
| `Database:QueueQuery(query, params)` | Server | `gamemode/core/database/sv_batch.lua` |
| `Database:QueueUpdate(tableName, values, where)` | Server | `gamemode/core/database/sv_batch.lua` |
| `Database:QueueUpsert(tableName, row)` | Server | `gamemode/core/database/sv_batch.lua` |
| `Database:RegisterDriver(name, driver)` | Server | `gamemode/core/database/sv_database.lua` |
| `Database:Requeue(ops)` | Server | `gamemode/core/database/sv_batch.lua` |
| `Database:RowValues(definition, row)` | Server | `gamemode/core/database/sv_query.lua` |
| `Database:RunMigrations(done)` | Server | `gamemode/core/database/sv_schema.lua` |
| `Database:Salvage(ops)` | Server | `gamemode/core/database/sv_batch.lua` |
| `Database:Scoped(where, params)` | Server | `gamemode/core/database/sv_query.lua` |
| `Database:Select(tableName, options, onSuccess, onError)` | Server | `gamemode/core/database/sv_query.lua` |
| `Database:SetFlushInterval(seconds)` | Server | `gamemode/core/database/sv_batch.lua` |
| `Database:SyncColumns(definition, done)` | Server | `gamemode/core/database/sv_schema.lua` |
| `Database:SyncIndexes(definition, done)` | Server | `gamemode/core/database/sv_schema.lua` |
| `Database:SyncTable(definition, done)` | Server | `gamemode/core/database/sv_schema.lua` |
| `Database:SyncTables(done)` | Server | `gamemode/core/database/sv_schema.lua` |
| `Database:Track(statement, startedAt)` | Server | `gamemode/core/database/sv_database.lua` |
| `Database:Transaction(statements, onSuccess, onError)` | Server | `gamemode/core/database/sv_database.lua` |
| `Database:Update(tableName, values, where, onSuccess, onError)` | Server | `gamemode/core/database/sv_query.lua` |
| `Database:UpdateSql(tableName, values, where)` | Server | `gamemode/core/database/sv_query.lua` |
| `Database:Upsert(tableName, row, onSuccess, onError)` | Server | `gamemode/core/database/sv_query.lua` |
| `Database:UpsertSql(tableName, rows)` | Server | `gamemode/core/database/sv_query.lua` |
| `Database:Wait()` | Server | `gamemode/core/database/sv_database.lua` |
| `Database:Where(where, params)` | Server | `gamemode/core/database/sv_query.lua` |

## DarkRP.Commands

| Function | Realm | Defined in |
| --- | --- | --- |
| `Commands:Available(ply)` | Server | `gamemode/core/commands/sv_commands.lua` |
| `Commands:CanRun(ply, definition)` | Server | `gamemode/core/commands/sv_commands.lua` |
| `Commands:CooldownRemaining(ply, definition)` | Server | `gamemode/core/commands/sv_commands.lua` |
| `Commands:Find(name)` | Server | `gamemode/core/commands/sv_commands.lua` |
| `Commands:Parse(ply, definition, raw)` | Server | `gamemode/core/commands/sv_commands.lua` |
| `Commands:Register(name, definition)` | Server | `gamemode/core/commands/sv_commands.lua` |
| `Commands:RegisterType(name, parser)` | Server | `gamemode/core/commands/sv_commands.lua` |
| `Commands:Remove(name)` | Server | `gamemode/core/commands/sv_commands.lua` |
| `Commands:RemoveOwner(owner)` | Server | `gamemode/core/commands/sv_commands.lua` |
| `Commands:RemoveShortcut(prefix)` | Server | `gamemode/core/commands/sv_commands.lua` |
| `Commands:Reply(ply, kind, phrase, ...)` | Server | `gamemode/core/commands/sv_commands.lua` |
| `Commands:RouteChat(ply, text)` | Server | `gamemode/core/commands/sv_commands.lua` |
| `Commands:Run(ply, name, raw)` | Server | `gamemode/core/commands/sv_commands.lua` |
| `Commands:Shortcut(prefix, name)` | Server | `gamemode/core/commands/sv_commands.lua` |
| `Commands:StartCooldown(ply, definition)` | Server | `gamemode/core/commands/sv_commands.lua` |
| `Commands:Usage(definition)` | Server | `gamemode/core/commands/sv_commands.lua` |

## DarkRP.Modules

| Function | Realm | Defined in |
| --- | --- | --- |
| `Modules:Boot()` | Shared | `gamemode/core/modules/sh_modules.lua` |
| `Modules:Candidates()` | Shared | `gamemode/core/modules/sh_modules.lua` |
| `Modules:Declare(path, folder, builtin)` | Shared | `gamemode/core/modules/sh_modules.lua` |
| `Modules:Dependents(id)` | Shared | `gamemode/core/modules/sh_modules.lua` |
| `Modules:Disable(id)` | Shared | `gamemode/core/modules/sh_modules.lua` |
| `Modules:Discover()` | Shared | `gamemode/core/modules/sh_modules.lua` |
| `Modules:Enable(id)` | Shared | `gamemode/core/modules/sh_modules.lua` |
| `Modules:FilesOf(module)` | Shared | `gamemode/core/modules/sh_modules.lua` |
| `Modules:Find(id)` | Shared | `gamemode/core/modules/sh_modules.lua` |
| `Modules:Get(id)` | Shared | `gamemode/core/modules/sh_modules.lua` |
| `Modules:IsDisabled(id)` | Shared | `gamemode/core/modules/sh_modules.lua` |
| `Modules:IsLoaded(id)` | Shared | `gamemode/core/modules/sh_modules.lua` |
| `Modules:LinksOf(module, active)` | Shared | `gamemode/core/modules/sh_modules.lua` |
| `Modules:List()` | Shared | `gamemode/core/modules/sh_modules.lua` |
| `Modules:Load(id)` | Shared | `gamemode/core/modules/sh_modules.lua` |
| `Modules:LoadConfig()` | Shared | `gamemode/core/modules/sh_modules.lua` |
| `Modules:LoadDirectory(path, options)` | Shared | `gamemode/core/modules/sh_modules.lua` |
| `Modules:LoadScripted(module)` | Shared | `gamemode/core/modules/sh_entities.lua` |
| `Modules:Loaded()` | Server | `gamemode/core/modules/sv_reload.lua` |
| `Modules:Prune(active)` | Shared | `gamemode/core/modules/sh_modules.lua` |
| `Modules:Publish(module)` | Server | `gamemode/core/modules/sv_reload.lua` |
| `Modules:PublishInactive()` | Server | `gamemode/core/modules/sv_reload.lua` |
| `Modules:PublishScripted(module)` | Shared | `gamemode/core/modules/sh_entities.lua` |
| `Modules:Reload(id)` | Shared | `gamemode/core/modules/sh_modules.lua` |
| `Modules:ReloadConfig()` | Shared | `gamemode/core/modules/sh_modules.lua` |
| `Modules:Resolve()` | Shared | `gamemode/core/modules/sh_modules.lua` |
| `Modules:Scan(basePath, builtin)` | Shared | `gamemode/core/modules/sh_modules.lua` |
| `Modules:SetEnabled(id, enabled)` | Server | `gamemode/core/modules/sv_reload.lua` |
| `Modules:Unload(id, keepServices)` | Shared | `gamemode/core/modules/sh_modules.lua` |
| `Modules:UnmetRequirement(module, active)` | Shared | `gamemode/core/modules/sh_modules.lua` |
| `Modules:WarnOptional(module, active)` | Shared | `gamemode/core/modules/sh_modules.lua` |

## DarkRP.Lang

| Function | Realm | Defined in |
| --- | --- | --- |
| `Lang:Add(language, phrases)` | Shared | `gamemode/core/foundation/sh_lang.lua` |
| `Lang:Get(key, ...)` | Shared | `gamemode/core/foundation/sh_lang.lua` |
| `Lang:Has(key)` | Shared | `gamemode/core/foundation/sh_lang.lua` |
| `Lang:Languages()` | Shared | `gamemode/core/foundation/sh_lang.lua` |
| `Lang:Raw(key)` | Shared | `gamemode/core/foundation/sh_lang.lua` |
| `Lang:SetActive(language)` | Shared | `gamemode/core/foundation/sh_lang.lua` |

## DarkRP.Log

| Function | Realm | Defined in |
| --- | --- | --- |
| `Log:ClearLevel(category)` | Shared | `gamemode/core/foundation/sh_log.lua` |
| `Log:Debug(category, message, ...)` | Shared | `gamemode/core/foundation/sh_log.lua` |
| `Log:Error(category, message, ...)` | Shared | `gamemode/core/foundation/sh_log.lua` |
| `Log:Info(category, message, ...)` | Shared | `gamemode/core/foundation/sh_log.lua` |
| `Log:IsEnabled(level, category)` | Shared | `gamemode/core/foundation/sh_log.lua` |
| `Log:SetLevel(level, category)` | Shared | `gamemode/core/foundation/sh_log.lua` |
| `Log:Subscribe(id, callback)` | Shared | `gamemode/core/foundation/sh_log.lua` |
| `Log:Unsubscribe(id)` | Shared | `gamemode/core/foundation/sh_log.lua` |
| `Log:Warn(category, message, ...)` | Shared | `gamemode/core/foundation/sh_log.lua` |
| `Log:Write(level, category, message, ...)` | Shared | `gamemode/core/foundation/sh_log.lua` |

## DarkRP.Profiler

| Function | Realm | Defined in |
| --- | --- | --- |
| `Profiler:Elapsed()` | Shared | `gamemode/core/foundation/sh_profiler.lua` |
| `Profiler:IsActive()` | Shared | `gamemode/core/foundation/sh_profiler.lua` |
| `Profiler:Measure(category, name, callback, ...)` | Shared | `gamemode/core/foundation/sh_profiler.lua` |
| `Profiler:Print(options)` | Shared | `gamemode/core/foundation/sh_profiler.lua` |
| `Profiler:Record(category, name, elapsed)` | Shared | `gamemode/core/foundation/sh_profiler.lua` |
| `Profiler:Report(options)` | Shared | `gamemode/core/foundation/sh_profiler.lua` |
| `Profiler:Reset()` | Shared | `gamemode/core/foundation/sh_profiler.lua` |
| `Profiler:Start()` | Shared | `gamemode/core/foundation/sh_profiler.lua` |
| `Profiler:Stop()` | Shared | `gamemode/core/foundation/sh_profiler.lua` |
| `Profiler:Wrap(category, name, callback)` | Shared | `gamemode/core/foundation/sh_profiler.lua` |

## DarkRP.Compat

| Function | Realm | Defined in |
| --- | --- | --- |
| `Compat:Clear()` | Shared | `gamemode/core/foundation/sh_compat.lua` |
| `Compat:Deprecated(name, replacement, level)` | Shared | `gamemode/core/foundation/sh_compat.lua` |
| `Compat:Record(key, message, site)` | Shared | `gamemode/core/foundation/sh_compat.lua` |
| `Compat:Report()` | Shared | `gamemode/core/foundation/sh_compat.lua` |
| `Compat:Unsupported(name, detail, level)` | Shared | `gamemode/core/foundation/sh_compat.lua` |
| `Compat:Warn(key, message, level)` | Shared | `gamemode/core/foundation/sh_compat.lua` |
| `Compat:Wrap(name, replacement, callback)` | Shared | `gamemode/core/foundation/sh_compat.lua` |

## DarkRP.Util

| Function | Realm | Defined in |
| --- | --- | --- |
| `Util.Cooldown(duration)` | Shared | `gamemode/core/foundation/sh_util.lua` |
| `Util.Decode(text)` | Shared | `gamemode/core/foundation/sh_util.lua` |
| `Util.Encode(value)` | Shared | `gamemode/core/foundation/sh_util.lua` |
| `Util.EyeTrace(ply, range)` | Shared | `gamemode/core/foundation/sh_util.lua` |
| `Util.FindPlayer(query)` | Shared | `gamemode/core/foundation/sh_util.lua` |
| `Util.FormatDuration(seconds)` | Shared | `gamemode/core/foundation/sh_util.lua` |
| `Util.FormatId(id)` | Shared | `gamemode/core/foundation/sh_util.lua` |
| `Util.IsFinite(value)` | Shared | `gamemode/core/foundation/sh_util.lua` |
| `Util.Parallel(tasks, done)` | Shared | `gamemode/core/foundation/sh_util.lua` |
| `Util.ParseDuration(text)` | Shared | `gamemode/core/foundation/sh_util.lua` |
| `Util.Series(steps, done)` | Shared | `gamemode/core/foundation/sh_util.lua` |

## DarkRP.Defaults

| Function | Realm | Defined in |
| --- | --- | --- |
| `Defaults:Disable(kind, id)` | Shared | `gamemode/core/modules/sh_defaults.lua` |
| `Defaults:Enable(kind, id)` | Shared | `gamemode/core/modules/sh_defaults.lua` |
| `Defaults:IsDisabled(kind, id)` | Shared | `gamemode/core/modules/sh_defaults.lua` |

## DarkRP.Version

| Function | Realm | Defined in |
| --- | --- | --- |
| `Version.Compare(left, right)` | Shared | `gamemode/core/foundation/sh_version.lua` |
| `Version.Parse(text)` | Shared | `gamemode/core/foundation/sh_version.lua` |
| `Version.Satisfies(version, range)` | Shared | `gamemode/core/foundation/sh_version.lua` |

## DarkRP.Admin

| Function | Realm | Defined in |
| --- | --- | --- |
| `Admin:ActorId(actor)` | Server | `gamemode/modules/admin/sv_punishments.lua` |
| `Admin:ActorName(actor)` | Server | `gamemode/modules/admin/sv_authorize.lua` |
| `Admin:AllowedSections(actor)` | Server | `gamemode/modules/admin/sv_investigate.lua` |
| `Admin:AnnouncePunishment(punishment, actor)` | Server | `gamemode/modules/admin/sv_authorize.lua` |
| `Admin:ApplyCloak(ply)` | Server | `gamemode/modules/admin/sv_state.lua` |
| `Admin:ApplyRevocation(punishment, actor)` | Server | `gamemode/modules/admin/sv_punishments.lua` |
| `Admin:ApplySpectate(ply, session)` | Server | `gamemode/modules/admin/sv_spectate.lua` |
| `Admin:ApplyWarningThresholds(steamId)` | Server | `gamemode/modules/admin/sv_enforcement.lua` |
| `Admin:AuditPage(filter, page, callback)` | Server | `gamemode/modules/admin/sv_audit_viewer.lua` |
| `Admin:BanLengthProblem(actor, duration)` | Server | `gamemode/modules/admin/sv_authorize.lua` |
| `Admin:BanMessage(punishment)` | Server | `gamemode/modules/admin/sv_enforcement.lua` |
| `Admin:CanLift(actor, punishment, callback)` | Server | `gamemode/modules/admin/sv_punishments.lua` |
| `Admin:CanTarget(actor, target, callback)` | Server | `gamemode/modules/admin/sv_authorize.lua` |
| `Admin:Canonical(punishment)` | Server | `gamemode/modules/admin/sv_punishments.lua` |
| `Admin:CleanReason(text)` | Server | `gamemode/modules/admin/sv_punishments.lua` |
| `Admin:CountActiveWarnings(steamId, callback)` | Server | `gamemode/modules/admin/sv_punishments.lua` |
| `Admin:CycleSpectateMode(ply)` | Server | `gamemode/modules/admin/sv_spectate.lua` |
| `Admin:CycleSpectateTarget(ply, direction)` | Server | `gamemode/modules/admin/sv_spectate.lua` |
| `Admin:DropRestriction(steamId, kind, notify)` | Server | `gamemode/modules/admin/sv_enforcement.lua` |
| `Admin:DurationText(punishment)` | Server | `gamemode/modules/admin/sv_punishments.lua` |
| `Admin:Enforce(punishment, ply)` | Server | `gamemode/modules/admin/sv_enforcement.lua` |
| `Admin:ExpiryFor(kind, duration, now)` | Server | `gamemode/modules/admin/sv_punishments.lua` |
| `Admin:Find(id, callback)` | Server | `gamemode/modules/admin/sv_punishments.lua` |
| `Admin:FindSpot(origin, ignore)` | Server | `gamemode/modules/admin/sv_state.lua` |
| `Admin:ForceName(ply, name)` | Server | `gamemode/modules/admin/sv_state.lua` |
| `Admin:FromRow(row)` | Server | `gamemode/modules/admin/sv_punishments.lua` |
| `Admin:GetBan(steamId)` | Server | `gamemode/modules/admin/sv_enforcement.lua` |
| `Admin:GetReport(steamId)` | Client | `gamemode/modules/admin/cl_admin.lua` |
| `Admin:GetRestriction(ply, kind)` | Server | `gamemode/modules/admin/sv_enforcement.lua` |
| `Admin:GetSpectateTarget(ply)` | Server | `gamemode/modules/admin/sv_spectate.lua` |
| `Admin:HasGod(ply)` | Server | `gamemode/modules/admin/sv_state.lua` |
| `Admin:HasNoclip(ply)` | Server | `gamemode/modules/admin/sv_state.lua` |
| `Admin:History(target, callback, limit)` | Server | `gamemode/modules/admin/sv_punishments.lua` |
| `Admin:HoldRestriction(punishment, ply)` | Server | `gamemode/modules/admin/sv_enforcement.lua` |
| `Admin:InspectEntity(entity)` | Server | `gamemode/modules/admin/sv_inspect.lua` |
| `Admin:Investigate(target, callback, sections)` | Server | `gamemode/modules/admin/sv_investigate.lua` |
| `Admin:IsActive(punishment, now)` | Server | `gamemode/modules/admin/sv_punishments.lua` |
| `Admin:IsBanned(steamId)` | Server | `gamemode/modules/admin/sv_enforcement.lua` |
| `Admin:IsCloaked(ply)` | Server | `gamemode/modules/admin/sv_state.lua` |
| `Admin:IsFrozen(ply)` | Server | `gamemode/modules/admin/sv_state.lua` |
| `Admin:IsGagged(ply)` | Server | `gamemode/modules/admin/sv_enforcement.lua` |
| `Admin:IsMuted(ply)` | Server | `gamemode/modules/admin/sv_enforcement.lua` |
| `Admin:IsPermanent(punishment)` | Server | `gamemode/modules/admin/sv_punishments.lua` |
| `Admin:IsSpectating(ply)` | Server | `gamemode/modules/admin/sv_spectate.lua` |
| `Admin:KickMessage(punishment)` | Server | `gamemode/modules/admin/sv_enforcement.lua` |
| `Admin:Lift(target, kind, actor, callback)` | Server | `gamemode/modules/admin/sv_punishments.lua` |
| `Admin:LiftEach(punishments, actor, callback)` | Server | `gamemode/modules/admin/sv_punishments.lua` |
| `Admin:LoadBans(done)` | Server | `gamemode/modules/admin/sv_enforcement.lua` |
| `Admin:Log(action, actor, target, data)` | Server | `gamemode/modules/admin/sv_punishments.lua` |
| `Admin:Moderate(actor, target, kind, duration, reason)` | Server | `gamemode/modules/admin/sv_authorize.lua` |
| `Admin:NameOf(steamId)` | Server | `gamemode/modules/admin/sv_authorize.lua` |
| `Admin:OpenInvestigation(steamId)` | Client | `gamemode/modules/admin/cl_admin.lua` |
| `Admin:Punish(target, kind, options)` | Server | `gamemode/modules/admin/sv_punishments.lua` |
| `Admin:Recipients()` | Server | `gamemode/modules/admin/sv_authorize.lua` |
| `Admin:RegisterView(id, view)` | Client | `gamemode/modules/admin/cl_admin.lua` |
| `Admin:Release(punishment)` | Server | `gamemode/modules/admin/sv_enforcement.lua` |
| `Admin:ReloadBan(steamId)` | Server | `gamemode/modules/admin/sv_enforcement.lua` |
| `Admin:RequestAudit(page)` | Client | `gamemode/modules/admin/cl_admin.lua` |
| `Admin:RequestHistory(steamId)` | Client | `gamemode/modules/admin/cl_admin.lua` |
| `Admin:RequestInvestigation(steamId)` | Client | `gamemode/modules/admin/cl_admin.lua` |
| `Admin:RequestSearch(text)` | Client | `gamemode/modules/admin/cl_admin.lua` |
| `Admin:Return(ply)` | Server | `gamemode/modules/admin/sv_state.lua` |
| `Admin:Revoke(id, actor, callback)` | Server | `gamemode/modules/admin/sv_punishments.lua` |
| `Admin:Run(command, ...)` | Client | `gamemode/modules/admin/cl_admin.lua` |
| `Admin:Save(punishment)` | Server | `gamemode/modules/admin/sv_punishments.lua` |
| `Admin:SelectActive(steamId, kind, callback)` | Server | `gamemode/modules/admin/sv_punishments.lua` |
| `Admin:SendEntityInfo(actor, entity)` | Server | `gamemode/modules/admin/sv_inspect.lua` |
| `Admin:SendInvestigation(actor, target)` | Server | `gamemode/modules/admin/sv_investigate.lua` |
| `Admin:SendReport(actor, report)` | Server | `gamemode/modules/admin/sv_investigate.lua` |
| `Admin:SetCloaked(ply, cloaked)` | Server | `gamemode/modules/admin/sv_state.lua` |
| `Admin:SetFrozen(ply, frozen)` | Server | `gamemode/modules/admin/sv_state.lua` |
| `Admin:SetGod(ply, enabled)` | Server | `gamemode/modules/admin/sv_state.lua` |
| `Admin:SetNoclip(ply, enabled)` | Server | `gamemode/modules/admin/sv_state.lua` |
| `Admin:Spectate(ply, target)` | Server | `gamemode/modules/admin/sv_spectate.lua` |
| `Admin:SpectateCandidates(ply)` | Server | `gamemode/modules/admin/sv_spectate.lua` |
| `Admin:SpectatorsOf(target)` | Server | `gamemode/modules/admin/sv_spectate.lua` |
| `Admin:StateOf(punishment)` | Server | `gamemode/modules/admin/sv_authorize.lua` |
| `Admin:StopSpectating(ply)` | Server | `gamemode/modules/admin/sv_spectate.lua` |
| `Admin:Stronger(current, candidate)` | Server | `gamemode/modules/admin/sv_punishments.lua` |
| `Admin:Sweep()` | Server | `gamemode/modules/admin/sv_enforcement.lua` |
| `Admin:TargetWeight(steamId, callback)` | Server | `gamemode/modules/admin/sv_authorize.lua` |
| `Admin:Teleport(ply, position)` | Server | `gamemode/modules/admin/sv_state.lua` |
| `Admin:VisibleViews()` | Client | `gamemode/modules/admin/cl_admin.lua` |

## DarkRP.Agendas

| Function | Realm | Defined in |
| --- | --- | --- |
| `Agendas:AddText(agenda, text, actor)` | Server | `gamemode/modules/agendas/sv_agendas.lua` |
| `Agendas:Compose(lines)` | Server | `gamemode/modules/agendas/sv_agendas.lua` |
| `Agendas:Get(id)` | Shared | `gamemode/modules/agendas/sh_agendas.lua` |
| `Agendas:GetAll()` | Shared | `gamemode/modules/agendas/sh_agendas.lua` |
| `Agendas:IsManager(ply, agenda)` | Shared | `gamemode/modules/agendas/sh_agendas.lua` |
| `Agendas:Lines(text)` | Server | `gamemode/modules/agendas/sv_agendas.lua` |
| `Agendas:Members(agenda)` | Server | `gamemode/modules/agendas/sv_agendas.lua` |
| `Agendas:Of(ply)` | Shared | `gamemode/modules/agendas/sh_agendas.lua` |
| `Agendas:OfJob(jobId)` | Shared | `gamemode/modules/agendas/sh_agendas.lua` |
| `Agendas:Publish(ply)` | Server | `gamemode/modules/agendas/sv_agendas.lua` |
| `Agendas:Rebuild()` | Shared | `gamemode/modules/agendas/sh_agendas.lua` |
| `Agendas:Register(id, definition)` | Shared | `gamemode/modules/agendas/sh_agendas.lua` |
| `Agendas:Remove(id)` | Shared | `gamemode/modules/agendas/sh_agendas.lua` |
| `Agendas:SetLines(agenda, lines, actor)` | Server | `gamemode/modules/agendas/sv_agendas.lua` |
| `Agendas:SetText(agenda, text, actor)` | Server | `gamemode/modules/agendas/sv_agendas.lua` |

## DarkRP.Audit

| Function | Realm | Defined in |
| --- | --- | --- |
| `Audit:Log(category, action, details)` | Server | `gamemode/modules/audit/sv_audit.lua` |
| `Audit:Prune()` | Server | `gamemode/modules/audit/sv_audit.lua` |
| `Audit:Query(filter, callback)` | Server | `gamemode/modules/audit/sv_audit.lua` |
| `Audit:Recent(limit, category)` | Server | `gamemode/modules/audit/sv_audit.lua` |

## DarkRP.Business

| Function | Realm | Defined in |
| --- | --- | --- |
| `Business:Account(business)` | Server | `gamemode/modules/business/sv_business.lua` |
| `Business:Apply(ply, business)` | Server | `gamemode/modules/business/sv_staff.lua` |
| `Business:Close(business, actor)` | Server | `gamemode/modules/business/sv_business.lua` |
| `Business:CloseStockFor(business, steamId)` | Server | `gamemode/modules/business/sv_staff.lua` |
| `Business:CountShops(business)` | Server | `gamemode/modules/business/sv_shop.lua` |
| `Business:Create(ply, name, callback)` | Server | `gamemode/modules/business/sv_business.lua` |
| `Business:Deposit(ply, business, amount)` | Server | `gamemode/modules/business/sv_business.lua` |
| `Business:Fire(business, actor, steamId)` | Server | `gamemode/modules/business/sv_staff.lua` |
| `Business:Get(id)` | Server | `gamemode/modules/business/sv_business.lua` |
| `Business:Hire(business, actor, target)` | Server | `gamemode/modules/business/sv_staff.lua` |
| `Business:InShopRange(ply, entity)` | Server | `gamemode/modules/business/sv_shop.lua` |
| `Business:IsManager(ply, business)` | Server | `gamemode/modules/business/sv_business.lua` |
| `Business:IsOwner(ply, business)` | Server | `gamemode/modules/business/sv_business.lua` |
| `Business:IsStaff(ply, business)` | Server | `gamemode/modules/business/sv_business.lua` |
| `Business:Listings(business)` | Server | `gamemode/modules/business/sv_shop.lua` |
| `Business:Load(id, callback)` | Server | `gamemode/modules/business/sv_business.lua` |
| `Business:Members(business)` | Server | `gamemode/modules/business/sv_business.lua` |
| `Business:NameInUse(name)` | Server | `gamemode/modules/business/sv_business.lua` |
| `Business:NameOf(ply)` | Shared | `gamemode/modules/business/sh_business.lua` |
| `Business:Of(ply)` | Server | `gamemode/modules/business/sv_business.lua` |
| `Business:OfShop(entity)` | Server | `gamemode/modules/business/sv_shop.lua` |
| `Business:OpenStock(ply, shop)` | Server | `gamemode/modules/business/sv_shop.lua` |
| `Business:OwnedBy(steamId)` | Server | `gamemode/modules/business/sv_business.lua` |
| `Business:OwnerKey(business)` | Server | `gamemode/modules/business/sv_business.lua` |
| `Business:PayAllWages()` | Server | `gamemode/modules/business/sv_staff.lua` |
| `Business:PayOut(business, actor)` | Server | `gamemode/modules/business/sv_business.lua` |
| `Business:PayWages(business)` | Server | `gamemode/modules/business/sv_staff.lua` |
| `Business:PlaceShop(ply, business)` | Server | `gamemode/modules/business/sv_shop.lua` |
| `Business:PriceBounds(itemId)` | Server | `gamemode/modules/business/sv_shop.lua` |
| `Business:Publish(steamId)` | Server | `gamemode/modules/business/sv_business.lua` |
| `Business:Purchase(buyer, shop, itemId)` | Server | `gamemode/modules/business/sv_shop.lua` |
| `Business:Register(ply, name)` | Server | `gamemode/modules/business/sv_business.lua` |
| `Business:RegisterShop(entity)` | Server | `gamemode/modules/business/sv_shop.lua` |
| `Business:RemoveShop(ply, shop)` | Server | `gamemode/modules/business/sv_shop.lua` |
| `Business:RequestBrowse(shop)` | Client | `gamemode/modules/business/cl_business.lua` |
| `Business:RequestBuy(shop, itemId)` | Client | `gamemode/modules/business/cl_business.lua` |
| `Business:Save(business)` | Server | `gamemode/modules/business/sv_business.lua` |
| `Business:SendShop(ply, shop)` | Server | `gamemode/modules/business/sv_shop.lua` |
| `Business:SetPrice(business, actor, itemId, price)` | Server | `gamemode/modules/business/sv_shop.lua` |
| `Business:SetRole(business, actor, steamId, role)` | Server | `gamemode/modules/business/sv_staff.lua` |
| `Business:SetWage(business, actor, steamId, wage)` | Server | `gamemode/modules/business/sv_staff.lua` |
| `Business:Stock(business)` | Server | `gamemode/modules/business/sv_business.lua` |
| `Business:UnregisterShop(entity)` | Server | `gamemode/modules/business/sv_shop.lua` |
| `Business:Unwind(inventory, stock, unit, buyer, business, receipt)` | Server | `gamemode/modules/business/sv_shop.lua` |
| `Business:ValidateName(name)` | Server | `gamemode/modules/business/sv_business.lua` |
| `Business:Withdraw(ply, business, amount)` | Server | `gamemode/modules/business/sv_business.lua` |

## DarkRP.Chat

| Function | Realm | Defined in |
| --- | --- | --- |
| `Chat:BypassesLimits(ply)` | Server | `gamemode/modules/chat/sv_chat.lua` |
| `Chat:CanHear(listener, speaker, channelId, context)` | Server | `gamemode/modules/chat/sv_chat.lua` |
| `Chat:Charge(ply, channel)` | Server | `gamemode/modules/chat/sv_chat.lua` |
| `Chat:CheckFlood(ply, text)` | Server | `gamemode/modules/chat/sv_spam.lua` |
| `Chat:ClearFlood(ply)` | Server | `gamemode/modules/chat/sv_spam.lua` |
| `Chat:CooldownOf(channel)` | Server | `gamemode/modules/chat/sv_chat.lua` |
| `Chat:CooldownRemaining(ply, channel)` | Server | `gamemode/modules/chat/sv_chat.lua` |
| `Chat:Deliver(channel, speaker, text, context)` | Server | `gamemode/modules/chat/sv_chat.lua` |
| `Chat:Denial(ply, channel, text, context)` | Server | `gamemode/modules/chat/sv_chat.lua` |
| `Chat:Display(channelId, speakerIndex, targetIndex, label, text, flags)` | Client | `gamemode/modules/chat/cl_chat.lua` |
| `Chat:DisplaySystem(text)` | Client | `gamemode/modules/chat/cl_chat.lua` |
| `Chat:FindRadio(ply, text)` | Shared | `gamemode/modules/chat/sh_radio.lua` |
| `Chat:FlagsOf(speaker, text)` | Server | `gamemode/modules/chat/sv_chat.lua` |
| `Chat:GetChannel(id)` | Shared | `gamemode/modules/chat/sh_chat.lua` |
| `Chat:GetChannels()` | Shared | `gamemode/modules/chat/sh_chat.lua` |
| `Chat:GetPartner(ply)` | Server | `gamemode/modules/chat/sv_chat.lua` |
| `Chat:GetTags()` | Shared | `gamemode/modules/chat/sh_tags.lua` |
| `Chat:GroupColor(id)` | Shared | `gamemode/modules/chat/sh_radio.lua` |
| `Chat:GroupName(id)` | Shared | `gamemode/modules/chat/sh_radio.lua` |
| `Chat:IsFloodMuted(ply)` | Server | `gamemode/modules/chat/sv_spam.lua` |
| `Chat:IsGroupMember(ply, id)` | Shared | `gamemode/modules/chat/sh_radio.lua` |
| `Chat:IsRadioMember(ply, id)` | Shared | `gamemode/modules/chat/sh_radio.lua` |
| `Chat:IsTyping(ply)` | Shared | `gamemode/modules/chat/sh_typing.lua` |
| `Chat:LifeDenial(ply, channel)` | Server | `gamemode/modules/chat/sv_chat.lua` |
| `Chat:LocalIndex()` | Client | `gamemode/modules/chat/cl_chat.lua` |
| `Chat:OnChannelRegistered(channel)` | Server | `gamemode/modules/chat/sv_commands.lua` |
| `Chat:ParseMarkup(text, options)` | Shared | `gamemode/modules/chat/sh_markup.lua` |
| `Chat:PrefersToSee(listener, channel)` | Server | `gamemode/modules/chat/sv_chat.lua` |
| `Chat:PrimaryGroup(ply)` | Shared | `gamemode/modules/chat/sh_radio.lua` |
| `Chat:PrimaryRadio(ply)` | Shared | `gamemode/modules/chat/sh_radio.lua` |
| `Chat:Print(channel, message)` | Client | `gamemode/modules/chat/cl_chat.lua` |
| `Chat:RadioChannelsOf(ply)` | Shared | `gamemode/modules/chat/sh_radio.lua` |
| `Chat:RadioColor(id)` | Shared | `gamemode/modules/chat/sh_radio.lua` |
| `Chat:RadioName(id)` | Shared | `gamemode/modules/chat/sh_radio.lua` |
| `Chat:RangeOf(channel)` | Shared | `gamemode/modules/chat/sh_chat.lua` |
| `Chat:RecipientsOf(speaker, channel, context)` | Server | `gamemode/modules/chat/sv_chat.lua` |
| `Chat:Record(channel, speaker, text)` | Server | `gamemode/modules/chat/sv_chat.lua` |
| `Chat:RegisterChannel(id, definition)` | Shared | `gamemode/modules/chat/sh_chat.lua` |
| `Chat:RegisterGroup(id, definition)` | Shared | `gamemode/modules/chat/sh_radio.lua` |
| `Chat:RegisterRadio(id, definition)` | Shared | `gamemode/modules/chat/sh_radio.lua` |
| `Chat:RegisterTag(id, definition)` | Shared | `gamemode/modules/chat/sh_tags.lua` |
| `Chat:Remember(message)` | Client | `gamemode/modules/chat/cl_chat.lua` |
| `Chat:RememberPartner(speaker, target)` | Server | `gamemode/modules/chat/sv_chat.lua` |
| `Chat:RemoveGroup(id)` | Shared | `gamemode/modules/chat/sh_radio.lua` |
| `Chat:RemoveRadio(id)` | Shared | `gamemode/modules/chat/sh_radio.lua` |
| `Chat:RemoveTag(id)` | Shared | `gamemode/modules/chat/sh_tags.lua` |
| `Chat:Resolve(value, ply)` | Shared | `gamemode/modules/chat/sh_chat.lua` |
| `Chat:Sanitize(text)` | Server | `gamemode/modules/chat/sv_chat.lua` |
| `Chat:Say(ply, text, teamOnly)` | Server | `gamemode/modules/chat/sv_chat.lua` |
| `Chat:Send(channelId, speaker, text, context)` | Server | `gamemode/modules/chat/sv_chat.lua` |
| `Chat:SetTyping(ply, typing)` | Server | `gamemode/modules/chat/sv_typing.lua` |
| `Chat:Speak(ply, channelId, text, context)` | Server | `gamemode/modules/chat/sv_chat.lua` |
| `Chat:SpeakGroup(ply, text)` | Server | `gamemode/modules/chat/sv_chat.lua` |
| `Chat:StartCooldown(ply, channel)` | Server | `gamemode/modules/chat/sv_chat.lua` |
| `Chat:StripMarkup(text)` | Shared | `gamemode/modules/chat/sh_markup.lua` |
| `Chat:System(target, phrase, ...)` | Server | `gamemode/modules/chat/sv_chat.lua` |
| `Chat:SystemText(target, text)` | Server | `gamemode/modules/chat/sv_chat.lua` |
| `Chat:TagsOf(ply)` | Shared | `gamemode/modules/chat/sh_tags.lua` |
| `Chat:Truncate(text, limit)` | Shared | `gamemode/modules/chat/sh_chat.lua` |
| `Chat:TrySpeak(ply, channelId, text, context)` | Server | `gamemode/modules/chat/sv_chat.lua` |
| `Chat:UsesBox()` | Client | `gamemode/modules/chat/cl_chat.lua` |

## DarkRP.CommandList

| Function | Realm | Defined in |
| --- | --- | --- |
| `CommandList:Get()` | Client | `gamemode/core/commands/cl_command_list.lua` |
| `CommandList:Request()` | Client | `gamemode/core/commands/cl_command_list.lua` |

## DarkRP.Crafting

| Function | Realm | Defined in |
| --- | --- | --- |
| `Crafting:Cancel(ply, phrase)` | Server | `gamemode/modules/crafting/sv_crafting.lua` |
| `Crafting:Check(ply, recipe, station)` | Server | `gamemode/modules/crafting/sv_crafting.lua` |
| `Crafting:CheckCapacity(ply, recipe)` | Server | `gamemode/modules/crafting/sv_crafting.lua` |
| `Crafting:CheckIngredients(ply, recipe)` | Server | `gamemode/modules/crafting/sv_crafting.lua` |
| `Crafting:CheckStation(ply, recipe, station)` | Server | `gamemode/modules/crafting/sv_crafting.lua` |
| `Crafting:Craft(ply, recipeId, station)` | Server | `gamemode/modules/crafting/sv_crafting.lua` |
| `Crafting:Duration(recipe)` | Shared | `gamemode/modules/crafting/sh_crafting.lua` |
| `Crafting:Finish(ply)` | Server | `gamemode/modules/crafting/sv_crafting.lua` |
| `Crafting:GetActive()` | Client | `gamemode/modules/crafting/cl_crafting.lua` |
| `Crafting:GetName(recipe)` | Shared | `gamemode/modules/crafting/sh_crafting.lua` |
| `Crafting:GetRecipe(id)` | Shared | `gamemode/modules/crafting/sh_crafting.lua` |
| `Crafting:GetRecipes(station)` | Shared | `gamemode/modules/crafting/sh_crafting.lua` |
| `Crafting:GetStation(id)` | Shared | `gamemode/modules/crafting/sh_crafting.lua` |
| `Crafting:HasIngredients(recipe)` | Client | `gamemode/modules/crafting/cl_crafting.lua` |
| `Crafting:HasMoved(ply, job)` | Server | `gamemode/modules/crafting/sv_crafting.lua` |
| `Crafting:IsAllowed(ply, recipe)` | Shared | `gamemode/modules/crafting/sh_crafting.lua` |
| `Crafting:IsCrafting(ply)` | Server | `gamemode/modules/crafting/sv_crafting.lua` |
| `Crafting:Open(ply, station)` | Server | `gamemode/modules/crafting/sv_crafting.lua` |
| `Crafting:OpenMenu(stationId, station)` | Client | `gamemode/modules/crafting/ui/cl_crafting_panel.lua` |
| `Crafting:Produce(ply, recipe)` | Server | `gamemode/modules/crafting/sv_crafting.lua` |
| `Crafting:Progress()` | Client | `gamemode/modules/crafting/cl_crafting.lua` |
| `Crafting:RegisterRecipe(id, definition)` | Shared | `gamemode/modules/crafting/sh_crafting.lua` |
| `Crafting:RegisterStation(id, definition)` | Shared | `gamemode/modules/crafting/sh_crafting.lua` |
| `Crafting:RemoveRecipe(id)` | Shared | `gamemode/modules/crafting/sh_crafting.lua` |
| `Crafting:RequestCancel()` | Client | `gamemode/modules/crafting/cl_crafting.lua` |
| `Crafting:RequestCraft(recipeId, station)` | Client | `gamemode/modules/crafting/cl_crafting.lua` |
| `Crafting:SendProgress(ply, recipe, duration, active, completed)` | Server | `gamemode/modules/crafting/sv_crafting.lua` |
| `Crafting:StationInRange(ply, entity)` | Server | `gamemode/modules/crafting/sv_crafting.lua` |
| `Crafting:StationOf(entity)` | Shared | `gamemode/modules/crafting/sh_crafting.lua` |
| `Crafting:Watch()` | Server | `gamemode/modules/crafting/sv_crafting.lua` |

## DarkRP.Currency

| Function | Realm | Defined in |
| --- | --- | --- |
| `Currency:Decimals()` | Shared | `gamemode/modules/economy/sh_currency.lua` |
| `Currency:Format(minor)` | Shared | `gamemode/modules/economy/sh_currency.lua` |
| `Currency:FormatMajor(major)` | Shared | `gamemode/modules/economy/sh_currency.lua` |
| `Currency:IsValidAmount(minor)` | Shared | `gamemode/modules/economy/sh_currency.lua` |
| `Currency:Parse(text)` | Shared | `gamemode/modules/economy/sh_currency.lua` |
| `Currency:Scale()` | Shared | `gamemode/modules/economy/sh_currency.lua` |
| `Currency:Symbol()` | Shared | `gamemode/modules/economy/sh_currency.lua` |
| `Currency:ToMajor(minor)` | Shared | `gamemode/modules/economy/sh_currency.lua` |
| `Currency:ToMinor(major)` | Shared | `gamemode/modules/economy/sh_currency.lua` |

## DarkRP.DPP

| Function | Realm | Defined in |
| --- | --- | --- |
| `DPP:BuddyList(identity)` | Server | `gamemode/modules/dpp/sv_buddies.lua` |
| `DPP:CanSpawn(ply, kind, identifier)` | Server | `gamemode/modules/dpp/sv_spawning.lua` |
| `DPP:CanTouch(ply, entity, action)` | Server | `gamemode/modules/dpp/sv_protection.lua` |
| `DPP:CanTouchContraption(ply, entity, action)` | Server | `gamemode/modules/dpp/sv_protection.lua` |
| `DPP:CanTouchPlayer(ply, target, action)` | Server | `gamemode/modules/dpp/sv_protection.lua` |
| `DPP:CanTouchUnowned(ply, entity, group)` | Server | `gamemode/modules/dpp/sv_protection.lua` |
| `DPP:CanUseTool(ply, tool)` | Server | `gamemode/modules/dpp/sv_tools.lua` |
| `DPP:CancelCleanup(steamId)` | Server | `gamemode/modules/dpp/sv_cleanup.lua` |
| `DPP:Carry(ply, entity)` | Server | `gamemode/modules/dpp/sv_antispam.lua` |
| `DPP:CheckSpawn(ply, kind, identifier, problemFor)` | Server | `gamemode/modules/dpp/sv_spawning.lua` |
| `DPP:Cleanup(identity, mode, kinds)` | Server | `gamemode/modules/dpp/sv_cleanup.lua` |
| `DPP:CleanupDisconnected()` | Server | `gamemode/modules/dpp/sv_cleanup.lua` |
| `DPP:ConsumeCooldown(ply)` | Server | `gamemode/modules/dpp/sv_spawning.lua` |
| `DPP:DamageSource(damage)` | Server | `gamemode/modules/dpp/sv_damage.lua` |
| `DPP:Deny(ply, problem, ...)` | Server | `gamemode/modules/dpp/sv_spawning.lua` |
| `DPP:DupeEntryProblem(ply, entry)` | Server | `gamemode/modules/dpp/sv_tools.lua` |
| `DPP:DupeProblem(ply, tool)` | Server | `gamemode/modules/dpp/sv_tools.lua` |
| `DPP:EntityProblem(ply, class)` | Server | `gamemode/modules/dpp/sv_spawning.lua` |
| `DPP:ForgetBuddies(steamId)` | Server | `gamemode/modules/dpp/sv_buddies.lua` |
| `DPP:Friends(ply)` | Server | `gamemode/modules/dpp/sv_buddies.lua` |
| `DPP:GetBuddies(identity)` | Server | `gamemode/modules/dpp/sv_buddies.lua` |
| `DPP:GetBuddyFlags(steamId)` | Client, Server | `gamemode/modules/dpp/cl_buddies.lua` |
| `DPP:GetBuddyList()` | Client | `gamemode/modules/dpp/cl_buddies.lua` |
| `DPP:GetPropLimit(ply)` | Server | `gamemode/modules/dpp/sv_spawning.lua` |
| `DPP:Ghost(entity, reason)` | Server | `gamemode/modules/dpp/sv_antispam.lua` |
| `DPP:HasFlag(flags, action)` | Shared | `gamemode/modules/dpp/sh_dpp.lua` |
| `DPP:Heat(ply)` | Server | `gamemode/modules/dpp/sv_antispam.lua` |
| `DPP:Hint(ply, phrase, ...)` | Server | `gamemode/modules/dpp/sv_spawning.lua` |
| `DPP:IsBuddy(ownerId, ply, action)` | Server | `gamemode/modules/dpp/sv_buddies.lua` |
| `DPP:IsEnabled()` | Shared | `gamemode/modules/dpp/sh_dpp.lua` |
| `DPP:IsEntityBlocked(class)` | Server | `gamemode/modules/dpp/sv_spawning.lua` |
| `DPP:IsGhosted(entity)` | Server | `gamemode/modules/dpp/sv_antispam.lua` |
| `DPP:IsModelBlocked(model)` | Server | `gamemode/modules/dpp/sv_spawning.lua` |
| `DPP:IsPropDamage(damage)` | Server | `gamemode/modules/dpp/sv_damage.lua` |
| `DPP:IsProtected(action)` | Server | `gamemode/modules/dpp/sv_protection.lua` |
| `DPP:IsToolRestricted(tool)` | Server | `gamemode/modules/dpp/sv_tools.lua` |
| `DPP:LoadBuddies(ply)` | Server | `gamemode/modules/dpp/sv_buddies.lua` |
| `DPP:ModelProblem(ply, kind, model)` | Server | `gamemode/modules/dpp/sv_spawning.lua` |
| `DPP:NormalizeModel(model)` | Server | `gamemode/modules/dpp/sv_spawning.lua` |
| `DPP:Overview()` | Server | `gamemode/modules/dpp/sv_cleanup.lua` |
| `DPP:PendingDupe(ply)` | Server | `gamemode/modules/dpp/sv_tools.lua` |
| `DPP:PublishLimit(ply)` | Server | `gamemode/modules/dpp/sv_spawning.lua` |
| `DPP:PublishLimits()` | Server | `gamemode/modules/dpp/sv_spawning.lua` |
| `DPP:RegisterBigProp(ply, entity, state)` | Server | `gamemode/modules/dpp/sv_antispam.lua` |
| `DPP:RegisterSpawn(ply, entity, kind)` | Server | `gamemode/modules/dpp/sv_antispam.lua` |
| `DPP:Release(entity)` | Server | `gamemode/modules/dpp/sv_antispam.lua` |
| `DPP:ScheduleCleanup(ply)` | Server | `gamemode/modules/dpp/sv_cleanup.lua` |
| `DPP:SetBuddy(owner, buddy, flags)` | Server | `gamemode/modules/dpp/sv_buddies.lua` |
| `DPP:SetBuddyFlags(steamId, flags)` | Client | `gamemode/modules/dpp/cl_buddies.lua` |
| `DPP:SetModelListed(model, listed)` | Server | `gamemode/modules/dpp/sv_spawning.lua` |
| `DPP:Settle(entity)` | Server | `gamemode/modules/dpp/sv_antispam.lua` |
| `DPP:SettleAll()` | Server | `gamemode/modules/dpp/sv_antispam.lua` |
| `DPP:ShouldCleanup(entity, steamId)` | Server | `gamemode/modules/dpp/sv_cleanup.lua` |
| `DPP:StoreBuddies(owner)` | Server | `gamemode/modules/dpp/sv_buddies.lua` |
| `DPP:SyncBuddies(owner)` | Server | `gamemode/modules/dpp/sv_buddies.lua` |
| `DPP:ToggleBuddy(steamId, action)` | Client | `gamemode/modules/dpp/cl_buddies.lua` |
| `DPP:TouchFlags(ply, entity)` | Server | `gamemode/modules/dpp/sv_protection.lua` |
| `DPP:TouchesPlayer(entity)` | Server | `gamemode/modules/dpp/sv_antispam.lua` |
| `DPP:Unghost(entity)` | Server | `gamemode/modules/dpp/sv_antispam.lua` |

## DarkRP.Dev

| Function | Realm | Defined in |
| --- | --- | --- |
| `Dev:AddViewer()` | Client | `gamemode/modules/devtools/cl_devtools.lua` |
| `Dev:Append(line)` | Client | `gamemode/modules/devtools/cl_devtools.lua` |
| `Dev:BuildConsole(parent)` | Client | `gamemode/modules/devtools/ui/cl_console.lua` |
| `Dev:Can(ply, node)` | Server | `gamemode/modules/devtools/sv_dev.lua` |
| `Dev:CanUseConsole()` | Client | `gamemode/modules/devtools/cl_devtools.lua` |
| `Dev:CheckDependencies()` | Server | `gamemode/modules/devtools/sv_modules.lua` |
| `Dev:CheckModule(module, loaded, problems)` | Server | `gamemode/modules/devtools/sv_modules.lua` |
| `Dev:ClearLines()` | Client | `gamemode/modules/devtools/cl_devtools.lua` |
| `Dev:ControllerLabels()` | Server | `gamemode/modules/devtools/sv_runtime.lua` |
| `Dev:DescribeConfig(key)` | Server | `gamemode/modules/devtools/sv_config.lua` |
| `Dev:DescribeModule(module)` | Server | `gamemode/modules/devtools/sv_modules.lua` |
| `Dev:Dispatch(ply, actions, name, args)` | Server | `gamemode/modules/devtools/sv_dev.lua` |
| `Dev:DumpEntity(entity)` | Server | `gamemode/modules/devtools/sv_dump.lua` |
| `Dev:DumpPlayer(target)` | Server | `gamemode/modules/devtools/sv_dump.lua` |
| `Dev:DumpVars()` | Server | `gamemode/modules/devtools/sv_dump.lua` |
| `Dev:FlushLogs()` | Server | `gamemode/modules/devtools/sv_logstream.lua` |
| `Dev:FormatValue(value)` | Server | `gamemode/modules/devtools/sv_dev.lua` |
| `Dev:IsSubscribed(ply)` | Server | `gamemode/modules/devtools/sv_logstream.lua` |
| `Dev:JoinOrNone(list)` | Server | `gamemode/modules/devtools/sv_dev.lua` |
| `Dev:NetRows(limit)` | Server | `gamemode/modules/devtools/sv_runtime.lua` |
| `Dev:OpenConsole()` | Client | `gamemode/modules/devtools/ui/cl_console.lua` |
| `Dev:OwnerOf(record, index)` | Server | `gamemode/modules/devtools/sv_profiler.lua` |
| `Dev:Print(ply, lines)` | Server | `gamemode/modules/devtools/sv_dev.lua` |
| `Dev:ProfileByModule()` | Server | `gamemode/modules/devtools/sv_profiler.lua` |
| `Dev:ProfilerElapsed()` | Server | `gamemode/modules/devtools/sv_profiler.lua` |
| `Dev:ProfilerLines(category, limit)` | Server | `gamemode/modules/devtools/sv_profiler.lua` |
| `Dev:PruneSubscribers()` | Server | `gamemode/modules/devtools/sv_logstream.lua` |
| `Dev:RemoveViewer()` | Client | `gamemode/modules/devtools/cl_devtools.lua` |
| `Dev:Require(ply, node)` | Server | `gamemode/modules/devtools/sv_dev.lua` |
| `Dev:ResetNetStats()` | Server | `gamemode/modules/devtools/sv_runtime.lua` |
| `Dev:RunCommand(text)` | Client | `gamemode/modules/devtools/cl_devtools.lua` |
| `Dev:SendBacklog(ply)` | Server | `gamemode/modules/devtools/sv_logstream.lua` |
| `Dev:SetStreaming(enabled)` | Client | `gamemode/modules/devtools/cl_devtools.lua` |
| `Dev:SetTracing(subject, enabled)` | Server | `gamemode/modules/devtools/sv_runtime.lua` |
| `Dev:StopLocalStream()` | Client | `gamemode/modules/devtools/cl_devtools.lua` |
| `Dev:Subscribe(ply)` | Server | `gamemode/modules/devtools/sv_logstream.lua` |
| `Dev:SubscriberList()` | Server | `gamemode/modules/devtools/sv_logstream.lua` |
| `Dev:SyncStream()` | Client | `gamemode/modules/devtools/cl_devtools.lua` |
| `Dev:Unsubscribe(ply)` | Server | `gamemode/modules/devtools/sv_logstream.lua` |
| `Dev:YesNo(value)` | Server | `gamemode/modules/devtools/sv_dev.lua` |

## DarkRP.Economy

| Function | Realm | Defined in |
| --- | --- | --- |
| `Economy:AccountList(ply)` | Server | `gamemode/modules/economy/sv_accounts.lua` |
| `Economy:AccountNumber(id)` | Shared | `gamemode/modules/economy/sh_economy.lua` |
| `Economy:AddMoney(target, amount, options)` | Server | `gamemode/modules/economy/sv_economy.lua` |
| `Economy:Announce(entry)` | Server | `gamemode/modules/economy/sv_ledger.lua` |
| `Economy:AnnounceFlow(entry)` | Server | `gamemode/modules/economy/sv_ledger.lua` |
| `Economy:Apply(entry)` | Server | `gamemode/modules/economy/sv_ledger.lua` |
| `Economy:CanAfford(ply, amount)` | Shared | `gamemode/modules/economy/sh_economy.lua` |
| `Economy:CancelOrder(order)` | Server | `gamemode/modules/economy/sv_recurring.lua` |
| `Economy:CancelOrdersFor(accountId)` | Server | `gamemode/modules/economy/sv_recurring.lua` |
| `Economy:CheckEntry(entry, projected)` | Server | `gamemode/modules/economy/sv_ledger.lua` |
| `Economy:CreateAccount(ownerType, ownerId, accountType, name)` | Server | `gamemode/modules/economy/sv_accounts.lua` |
| `Economy:CreateOrder(ply, source, targetId, amount, period, reason)` | Server | `gamemode/modules/economy/sv_recurring.lua` |
| `Economy:CreditOffline(accountId, amount, options, callback)` | Server | `gamemode/modules/economy/sv_ledger.lua` |
| `Economy:DeleteAccount(account)` | Server | `gamemode/modules/economy/sv_accounts.lua` |
| `Economy:DropMoney(ply, amount)` | Server | `gamemode/modules/economy/sv_cash.lua` |
| `Economy:DropPosition(ply)` | Server | `gamemode/modules/economy/sv_cash.lua` |
| `Economy:EnsureDefaults(ply, steamId)` | Server | `gamemode/modules/economy/sv_accounts.lua` |
| `Economy:Entry(from, to, amount, options)` | Server | `gamemode/modules/economy/sv_economy.lua` |
| `Economy:ExceedsWalletCap(account, balance)` | Server | `gamemode/modules/economy/sv_ledger.lua` |
| `Economy:FindAccount(ply, accountType)` | Server | `gamemode/modules/economy/sv_accounts.lua` |
| `Economy:FindAccountOf(ownerType, ownerId, accountType)` | Server | `gamemode/modules/economy/sv_accounts.lua` |
| `Economy:GetAccount(id)` | Client, Server | `gamemode/modules/economy/cl_economy.lua` |
| `Economy:GetAccountType(id)` | Shared | `gamemode/modules/economy/sh_economy.lua` |
| `Economy:GetAccounts()` | Client, Server | `gamemode/modules/economy/cl_economy.lua` |
| `Economy:GetAccountsOf(ownerType, ownerId)` | Server | `gamemode/modules/economy/sv_accounts.lua` |
| `Economy:GetBalance(target, selector)` | Server | `gamemode/modules/economy/sv_economy.lua` |
| `Economy:GetBalanceMinor(target, selector)` | Server | `gamemode/modules/economy/sv_economy.lua` |
| `Economy:GetMoney(ply)` | Shared | `gamemode/modules/economy/sh_economy.lua` |
| `Economy:GetMoneyMinor(ply)` | Shared | `gamemode/modules/economy/sh_economy.lua` |
| `Economy:GetOrders()` | Client | `gamemode/modules/economy/cl_economy.lua` |
| `Economy:GetSystemAccount(name)` | Server | `gamemode/modules/economy/sv_accounts.lua` |
| `Economy:GetTax(id)` | Shared | `gamemode/modules/economy/sh_taxes.lua` |
| `Economy:GetTaxRate(id)` | Shared | `gamemode/modules/economy/sh_taxes.lua` |
| `Economy:GetWallet(ply)` | Server | `gamemode/modules/economy/sv_accounts.lua` |
| `Economy:HasProcessed(key, callback)` | Server | `gamemode/modules/economy/sv_ledger.lua` |
| `Economy:Inspect(steamId, callback)` | Server | `gamemode/modules/economy/sv_economy.lua` |
| `Economy:IsNearBank(ply)` | Server | `gamemode/modules/economy/sv_banking.lua` |
| `Economy:IsOwnerLoaded(ownerType, ownerId)` | Server | `gamemode/modules/economy/sv_accounts.lua` |
| `Economy:IsTracked(account)` | Server | `gamemode/modules/economy/sv_ledger.lua` |
| `Economy:IsTransferable(accountType)` | Server | `gamemode/modules/economy/sv_banking.lua` |
| `Economy:LoadOrders(steamId, done)` | Server | `gamemode/modules/economy/sv_recurring.lua` |
| `Economy:LoadOwner(ownerType, ownerId, callback)` | Server | `gamemode/modules/economy/sv_accounts.lua` |
| `Economy:LooseCashCount()` | Server | `gamemode/modules/economy/sv_cash.lua` |
| `Economy:LooseCashOf(steamId)` | Server | `gamemode/modules/economy/sv_cash.lua` |
| `Economy:OpenBank(ply)` | Server | `gamemode/modules/economy/sv_banking.lua` |
| `Economy:OpenBankMenu()` | Client | `gamemode/modules/economy/ui/cl_bank.lua` |
| `Economy:OrdersOf(steamId)` | Server | `gamemode/modules/economy/sv_recurring.lua` |
| `Economy:OwnerKey(account)` | Server | `gamemode/modules/economy/sv_accounts.lua` |
| `Economy:OwnerPlayer(account)` | Server | `gamemode/modules/economy/sv_accounts.lua` |
| `Economy:Owns(ply, account)` | Server | `gamemode/modules/economy/sv_accounts.lua` |
| `Economy:ParseAccountNumber(text)` | Shared | `gamemode/modules/economy/sh_economy.lua` |
| `Economy:Pay(sender, receiver, amount, options)` | Server | `gamemode/modules/economy/sv_economy.lua` |
| `Economy:PayInterest()` | Server | `gamemode/modules/economy/sv_recurring.lua` |
| `Economy:PaySalary(ply, amount, options)` | Server | `gamemode/modules/economy/sv_economy.lua` |
| `Economy:Post(entry)` | Server | `gamemode/modules/economy/sv_ledger.lua` |
| `Economy:PostMany(entries, key)` | Server | `gamemode/modules/economy/sv_ledger.lua` |
| `Economy:PriceWithTax(price)` | Server | `gamemode/modules/economy/sv_economy.lua` |
| `Economy:Publish(account)` | Server | `gamemode/modules/economy/sv_accounts.lua` |
| `Economy:Purchase(buyer, price, options)` | Server | `gamemode/modules/economy/sv_economy.lua` |
| `Economy:ReceivingAccount(ply)` | Server | `gamemode/modules/economy/sv_banking.lua` |
| `Economy:Refund(account, minor)` | Server | `gamemode/modules/economy/sv_banking.lua` |
| `Economy:RegisterAccountType(id, definition)` | Shared | `gamemode/modules/economy/sh_economy.lua` |
| `Economy:RegisterAtm(entity)` | Server | `gamemode/modules/economy/sv_banking.lua` |
| `Economy:RegisterTax(id, definition)` | Shared | `gamemode/modules/economy/sh_taxes.lua` |
| `Economy:Reject(problem)` | Server | `gamemode/modules/economy/sv_ledger.lua` |
| `Economy:RequestClose(accountId)` | Client | `gamemode/modules/economy/cl_economy.lua` |
| `Economy:RequestDeposit(accountId, amount)` | Client | `gamemode/modules/economy/cl_economy.lua` |
| `Economy:RequestOpen(accountType, name)` | Client | `gamemode/modules/economy/cl_economy.lua` |
| `Economy:RequestOrder(accountId, number, amount, period, reason)` | Client | `gamemode/modules/economy/cl_economy.lua` |
| `Economy:RequestOrderCancel(orderId)` | Client | `gamemode/modules/economy/cl_economy.lua` |
| `Economy:RequestStatement(accountId)` | Client | `gamemode/modules/economy/cl_economy.lua` |
| `Economy:RequestTransfer(accountId, number, recipient, amount, note)` | Client | `gamemode/modules/economy/cl_economy.lua` |
| `Economy:RequestWithdraw(accountId, amount)` | Client | `gamemode/modules/economy/cl_economy.lua` |
| `Economy:ResolveAccount(target, selector)` | Server | `gamemode/modules/economy/sv_economy.lua` |
| `Economy:RunOrder(order)` | Server | `gamemode/modules/economy/sv_recurring.lua` |
| `Economy:RunOrders()` | Server | `gamemode/modules/economy/sv_recurring.lua` |
| `Economy:SalaryAccount(ply)` | Server | `gamemode/modules/economy/sv_economy.lua` |
| `Economy:SaveAccount(account)` | Server | `gamemode/modules/economy/sv_accounts.lua` |
| `Economy:SaveOrder(order)` | Server | `gamemode/modules/economy/sv_recurring.lua` |
| `Economy:SetFrozen(account, frozen, actor)` | Server | `gamemode/modules/economy/sv_economy.lua` |
| `Economy:SetMoney(target, amount, options)` | Server | `gamemode/modules/economy/sv_economy.lua` |
| `Economy:SetTaxRate(id, percent, actor)` | Server | `gamemode/modules/economy/sv_economy.lua` |
| `Economy:SettleOrder(order, ok)` | Server | `gamemode/modules/economy/sv_recurring.lua` |
| `Economy:SpawnMoney(position, minor, dropper)` | Server | `gamemode/modules/economy/sv_cash.lua` |
| `Economy:Statement(accountId, limit, callback)` | Server | `gamemode/modules/economy/sv_ledger.lua` |
| `Economy:SyncAccounts(ply)` | Server | `gamemode/modules/economy/sv_accounts.lua` |
| `Economy:SyncOrders(ply)` | Server | `gamemode/modules/economy/sv_recurring.lua` |
| `Economy:TakeMoney(target, amount, options)` | Server | `gamemode/modules/economy/sv_economy.lua` |
| `Economy:TaxOn(id, minor)` | Shared | `gamemode/modules/economy/sh_taxes.lua` |
| `Economy:Track(account)` | Server | `gamemode/modules/economy/sv_accounts.lua` |
| `Economy:Transfer(from, to, amount, options)` | Server | `gamemode/modules/economy/sv_economy.lua` |
| `Economy:TransferMinor(source, destination, minor, options)` | Server | `gamemode/modules/economy/sv_economy.lua` |
| `Economy:TransferOffline(source, accountId, minor, options, callback)` | Server | `gamemode/modules/economy/sv_banking.lua` |
| `Economy:TransferStored(source, accountId, minor, options, callback)` | Server | `gamemode/modules/economy/sv_banking.lua` |
| `Economy:UnloadOrders(steamId)` | Server | `gamemode/modules/economy/sv_recurring.lua` |
| `Economy:UnloadOwner(ownerType, ownerId)` | Server | `gamemode/modules/economy/sv_accounts.lua` |
| `Economy:UnregisterAtm(entity)` | Server | `gamemode/modules/economy/sv_banking.lua` |
| `Economy:Untrack(account)` | Server | `gamemode/modules/economy/sv_accounts.lua` |

## DarkRP.Economy.Prices

| Function | Realm | Defined in |
| --- | --- | --- |
| `Prices:AddModifier(id, callback, priority)` | Shared | `gamemode/modules/economy/sh_prices.lua` |
| `Prices:Define(key, price, details)` | Shared | `gamemode/modules/economy/sh_prices.lua` |
| `Prices:Get(key, ply, context)` | Shared | `gamemode/modules/economy/sh_prices.lua` |
| `Prices:GetBase(key)` | Shared | `gamemode/modules/economy/sh_prices.lua` |
| `Prices:IsDefined(key)` | Shared | `gamemode/modules/economy/sh_prices.lua` |
| `Prices:Keys()` | Shared | `gamemode/modules/economy/sh_prices.lua` |
| `Prices:RemoveModifier(id)` | Shared | `gamemode/modules/economy/sh_prices.lua` |

## DarkRP.HUD

| Function | Realm | Defined in |
| --- | --- | --- |
| `HUD:Hide(name)` | Client | `gamemode/modules/hud/cl_hud.lua` |
| `HUD:IsEnabled()` | Client | `gamemode/modules/hud/cl_hud.lua` |
| `HUD:Rebuild()` | Client | `gamemode/modules/hud/cl_hud.lua` |
| `HUD:Register(id, element)` | Client | `gamemode/modules/hud/cl_hud.lua` |
| `HUD:RegisterOverhead(id, line)` | Client | `gamemode/modules/hud/cl_overhead.lua` |
| `HUD:Remove(id)` | Client | `gamemode/modules/hud/cl_hud.lua` |
| `HUD:RemoveOverhead(id)` | Client | `gamemode/modules/hud/cl_overhead.lua` |
| `HUD:ReservedTop()` | Client | `gamemode/modules/hud/cl_status.lua` |
| `HUD:Show(name)` | Client | `gamemode/modules/hud/cl_hud.lua` |
| `HUD:VitalsBounds()` | Client | `gamemode/modules/hud/cl_vitals.lua` |

## DarkRP.Hitman

| Function | Realm | Defined in |
| --- | --- | --- |
| `Hitman:Accept(customer, hitman, target, price)` | Server | `gamemode/modules/hitman/sv_hitman.lua` |
| `Hitman:Answer(id, accepted)` | Server | `gamemode/modules/hitman/sv_hitman.lua` |
| `Hitman:Ask(customer, hitman, target, quoted)` | Server | `gamemode/modules/hitman/sv_hitman.lua` |
| `Hitman:CanRequest(customer, hitman, target, quoted)` | Server | `gamemode/modules/hitman/sv_hitman.lua` |
| `Hitman:CheckLimits(customer, hitman, target)` | Server | `gamemode/modules/hitman/sv_hitman.lua` |
| `Hitman:CheckParties(customer, hitman, target)` | Server | `gamemode/modules/hitman/sv_hitman.lua` |
| `Hitman:Clear(id)` | Server | `gamemode/modules/hitman/sv_hitman.lua` |
| `Hitman:Complete(id)` | Server | `gamemode/modules/hitman/sv_hitman.lua` |
| `Hitman:Confirm(hitman, target)` | Client | `gamemode/modules/hitman/cl_hitman.lua` |
| `Hitman:Fail(id, reason)` | Server | `gamemode/modules/hitman/sv_hitman.lua` |
| `Hitman:FailWhere(role, ply, reason)` | Server | `gamemode/modules/hitman/sv_hitman.lua` |
| `Hitman:GetContract(hitman)` | Server | `gamemode/modules/hitman/sv_hitman.lua` |
| `Hitman:GetPrice(ply)` | Shared | `gamemode/modules/hitman/sh_hitman.lua` |
| `Hitman:GetReward(ply)` | Shared | `gamemode/modules/hitman/sh_hitman.lua` |
| `Hitman:GetTarget(ply)` | Shared | `gamemode/modules/hitman/sh_hitman.lua` |
| `Hitman:HasContract(ply)` | Shared | `gamemode/modules/hitman/sh_hitman.lua` |
| `Hitman:IsBusy(hitman)` | Server | `gamemode/modules/hitman/sv_hitman.lua` |
| `Hitman:IsCustomer(ply)` | Server | `gamemode/modules/hitman/sv_hitman.lua` |
| `Hitman:IsHitman(ply)` | Shared | `gamemode/modules/hitman/sh_hitman.lua` |
| `Hitman:OpenRequest(hitman)` | Client | `gamemode/modules/hitman/cl_hitman.lua` |
| `Hitman:Request(customer, hitman, target, quoted)` | Server | `gamemode/modules/hitman/sv_hitman.lua` |
| `Hitman:SetPrice(ply, amount)` | Server | `gamemode/modules/hitman/sv_hitman.lua` |
| `Hitman:Targets(hitman)` | Client | `gamemode/modules/hitman/cl_hitman.lua` |
| `Hitman:TimeLeft(ply)` | Shared | `gamemode/modules/hitman/sh_hitman.lua` |

## DarkRP.Interactions

| Function | Realm | Defined in |
| --- | --- | --- |
| `Interactions:AskInput(definition, target)` | Client | `gamemode/modules/interaction/cl_interactions.lua` |
| `Interactions:Authorize(ply, definition, target)` | Server | `gamemode/modules/interaction/sv_interactions.lua` |
| `Interactions:Check(ply, definition, target)` | Server | `gamemode/modules/interaction/sv_interactions.lua` |
| `Interactions:CloseMenu()` | Client | `gamemode/modules/interaction/ui/cl_menu.lua` |
| `Interactions:CloseProfile()` | Client | `gamemode/modules/interaction/ui/cl_profile.lua` |
| `Interactions:CooldownRemaining(ply, definition)` | Server | `gamemode/modules/interaction/sv_interactions.lua` |
| `Interactions:Describe()` | Shared | `gamemode/modules/interaction/sh_interactions.lua` |
| `Interactions:Get(id)` | Shared | `gamemode/modules/interaction/sh_interactions.lua` |
| `Interactions:GetAll()` | Shared | `gamemode/modules/interaction/sh_interactions.lua` |
| `Interactions:GetAvailable(ply, target)` | Shared | `gamemode/modules/interaction/sh_interactions.lua` |
| `Interactions:GetFocus()` | Client | `gamemode/modules/interaction/cl_focus.lua` |
| `Interactions:GetKey()` | Client | `gamemode/modules/interaction/cl_interactions.lua` |
| `Interactions:HasLineOfSight(ply, target)` | Server | `gamemode/modules/interaction/sv_interactions.lua` |
| `Interactions:HasTargetKind(kind)` | Shared | `gamemode/modules/interaction/sh_interactions.lua` |
| `Interactions:InvalidateFocus()` | Client | `gamemode/modules/interaction/cl_focus.lua` |
| `Interactions:IsAllowed(ply, definition)` | Shared | `gamemode/modules/interaction/sh_interactions.lua` |
| `Interactions:IsAvailable(definition, ply, target)` | Shared | `gamemode/modules/interaction/sh_interactions.lua` |
| `Interactions:IsEnabled(definition)` | Shared | `gamemode/modules/interaction/sh_interactions.lua` |
| `Interactions:IsMenuOpen()` | Client | `gamemode/modules/interaction/ui/cl_menu.lua` |
| `Interactions:IsQuick()` | Client | `gamemode/modules/interaction/cl_interactions.lua` |
| `Interactions:IsWithinRange(ply, target, range)` | Shared | `gamemode/modules/interaction/sh_interactions.lua` |
| `Interactions:LabelOf(definition)` | Client | `gamemode/modules/interaction/cl_interactions.lua` |
| `Interactions:MatchesTarget(definition, target)` | Shared | `gamemode/modules/interaction/sh_interactions.lua` |
| `Interactions:MaxRange()` | Shared | `gamemode/modules/interaction/sh_interactions.lua` |
| `Interactions:OpenMenu()` | Client | `gamemode/modules/interaction/ui/cl_menu.lua` |
| `Interactions:OpenProfile(target)` | Client | `gamemode/modules/interaction/ui/cl_profile.lua` |
| `Interactions:ParseInput(prompt, input)` | Server | `gamemode/modules/interaction/sv_interactions.lua` |
| `Interactions:Preference(key, default)` | Client | `gamemode/modules/interaction/cl_interactions.lua` |
| `Interactions:RangeOf(definition)` | Shared | `gamemode/modules/interaction/sh_interactions.lua` |
| `Interactions:Rebuild()` | Shared | `gamemode/modules/interaction/sh_interactions.lua` |
| `Interactions:Register(id, definition)` | Shared | `gamemode/modules/interaction/sh_interactions.lua` |
| `Interactions:RegisterProfileField(id, field)` | Client | `gamemode/modules/interaction/ui/cl_profile.lua` |
| `Interactions:RegisterTargetKind(kind, matcher)` | Shared | `gamemode/modules/interaction/sh_interactions.lua` |
| `Interactions:Remove(id)` | Shared | `gamemode/modules/interaction/sh_interactions.lua` |
| `Interactions:RemoveProfileField(id)` | Client | `gamemode/modules/interaction/ui/cl_profile.lua` |
| `Interactions:Request(definition, target, input)` | Client | `gamemode/modules/interaction/cl_interactions.lua` |
| `Interactions:Run(ply, id, target, input)` | Server | `gamemode/modules/interaction/sv_interactions.lua` |
| `Interactions:SetFocus(target)` | Client | `gamemode/modules/interaction/cl_focus.lua` |
| `Interactions:ShowMenu(target, available)` | Client | `gamemode/modules/interaction/ui/cl_menu.lua` |
| `Interactions:StartCooldown(ply, definition)` | Server | `gamemode/modules/interaction/sv_interactions.lua` |
| `Interactions:Trigger(definition, target)` | Client | `gamemode/modules/interaction/cl_interactions.lua` |
| `Interactions:UpdateFocus()` | Client | `gamemode/modules/interaction/cl_focus.lua` |
| `Interactions:WarnUnknownKind(definition)` | Shared | `gamemode/modules/interaction/sh_interactions.lua` |

## DarkRP.Inventory

| Function | Realm | Defined in |
| --- | --- | --- |
| `Inventory:AddRestriction(id, check)` | Server | `gamemode/modules/inventory/sv_restrictions.lua` |
| `Inventory:AddViewer(ply, inventory, options)` | Server | `gamemode/modules/inventory/sv_sync.lua` |
| `Inventory:AdoptPersistentContainer(entity)` | Server | `gamemode/modules/inventory/sv_containers.lua` |
| `Inventory:AdoptRetired(retired, target, done)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:AllocateHandle()` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:BagCount(meta)` | Shared | `gamemode/modules/inventory/sh_inventory.lua` |
| `Inventory:BagLimit()` | Shared | `gamemode/modules/inventory/sh_inventory.lua` |
| `Inventory:BagOf(slot)` | Shared | `gamemode/modules/inventory/sh_inventory.lua` |
| `Inventory:BagPrice(owned)` | Shared | `gamemode/modules/inventory/sh_inventory.lua` |
| `Inventory:BagRange(bag)` | Shared | `gamemode/modules/inventory/sh_inventory.lua` |
| `Inventory:BagSlots()` | Shared | `gamemode/modules/inventory/sh_inventory.lua` |
| `Inventory:Break(item)` | Server | `gamemode/modules/inventory/sv_operations.lua` |
| `Inventory:BuyBag(ply)` | Server | `gamemode/modules/inventory/sv_bags.lua` |
| `Inventory:CanAccess(ply, inventory, write)` | Server | `gamemode/modules/inventory/sv_sync.lua` |
| `Inventory:CanBuyBag()` | Client, Server | `gamemode/modules/inventory/cl_inventory.lua` |
| `Inventory:CanEquip(ply, item, definition)` | Server | `gamemode/modules/inventory/sv_weapons.lua` |
| `Inventory:CanFit(target, itemId, amount)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:CanOpenContainer(ply, entity)` | Server | `gamemode/modules/inventory/sv_containers.lua` |
| `Inventory:CanReceive(ply, destination, item, amount, freedWeight)` | Server | `gamemode/modules/inventory/sv_operations.lua` |
| `Inventory:CanStack(occupant, item)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:CanStore(ply, weapon)` | Server | `gamemode/modules/inventory/sv_weapons.lua` |
| `Inventory:CanUse(ply, item, definition)` | Server | `gamemode/modules/inventory/sv_operations.lua` |
| `Inventory:CheckGlobal(holder, inventory, definition)` | Server | `gamemode/modules/inventory/sv_restrictions.lua` |
| `Inventory:CheckHolder(holder, inventory, definition, restrictions)` | Server | `gamemode/modules/inventory/sv_restrictions.lua` |
| `Inventory:CheckOwnership(ply, item, definition, destination)` | Server | `gamemode/modules/inventory/sv_operations.lua` |
| `Inventory:CheckRestrictions(holder, inventory, definition)` | Server | `gamemode/modules/inventory/sv_restrictions.lua` |
| `Inventory:ClearWaiting(inventory)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:CloneItem(item, amount)` | Server | `gamemode/modules/inventory/sv_instances.lua` |
| `Inventory:CloseAll(ply)` | Server | `gamemode/modules/inventory/sv_sync.lua` |
| `Inventory:CloseOutOfRange(ply, viewed)` | Server | `gamemode/modules/inventory/sv_sync.lua` |
| `Inventory:CloseViewers(inventory)` | Server | `gamemode/modules/inventory/sv_sync.lua` |
| `Inventory:ContextEnabled()` | Client | `gamemode/modules/inventory/cl_inventory.lua` |
| `Inventory:Count(target, itemId)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:CountIn(inventory, itemId)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:CountOwn(itemId)` | Client | `gamemode/modules/inventory/cl_inventory.lua` |
| `Inventory:Create(typeId, ownerType, ownerId, options)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:CreateContainerInventory(entity)` | Server | `gamemode/modules/inventory/sv_containers.lua` |
| `Inventory:CreateItem(definition, amount, options)` | Server | `gamemode/modules/inventory/sv_instances.lua` |
| `Inventory:Damage(item, amount)` | Server | `gamemode/modules/inventory/sv_operations.lua` |
| `Inventory:Delete(inventory)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:Destroy(item)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:Detach(item)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:Discard(item)` | Server | `gamemode/modules/inventory/sv_instances.lua` |
| `Inventory:Drop(ply, item, amount)` | Server | `gamemode/modules/inventory/sv_world.lua` |
| `Inventory:DropHeld(ply, item, weapon)` | Server | `gamemode/modules/inventory/sv_weapons.lua` |
| `Inventory:DropPosition(ply)` | Server | `gamemode/modules/inventory/sv_world.lua` |
| `Inventory:DropToWorld(ply, item, amount, position)` | Server | `gamemode/modules/inventory/sv_world.lua` |
| `Inventory:EnsurePlayerInventories(steamId)` | Server | `gamemode/modules/inventory/sv_players.lua` |
| `Inventory:Equip(ply, item)` | Server | `gamemode/modules/inventory/sv_weapons.lua` |
| `Inventory:Fill(inventory, definition, amount, options)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:FindBySerial(serial)` | Server | `gamemode/modules/inventory/sv_instances.lua` |
| `Inventory:FindFreeSlot(view, first, last)` | Client | `gamemode/modules/inventory/cl_inventory.lua` |
| `Inventory:FindStackSlot(view, record)` | Client | `gamemode/modules/inventory/cl_inventory.lua` |
| `Inventory:FindView(typeId, mine)` | Client | `gamemode/modules/inventory/cl_inventory.lua` |
| `Inventory:Forget(inventory)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:FormatAmount(amount)` | Client | `gamemode/modules/inventory/ui/cl_slot.lua` |
| `Inventory:FreeSlot(inventory)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:FreeSlotIn(inventory, first, last)` | Server | `gamemode/modules/inventory/sv_operations.lua` |
| `Inventory:Get(id)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:GetBagCount()` | Client | `gamemode/modules/inventory/cl_inventory.lua` |
| `Inventory:GetBagName(bag)` | Client | `gamemode/modules/inventory/cl_inventory.lua` |
| `Inventory:GetBagNames(ply)` | Server | `gamemode/modules/inventory/sv_bags.lua` |
| `Inventory:GetBags(ply)` | Server | `gamemode/modules/inventory/sv_bags.lua` |
| `Inventory:GetByHandle(handle)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:GetExternal()` | Client | `gamemode/modules/inventory/cl_inventory.lua` |
| `Inventory:GetItem(id)` | Server | `gamemode/modules/inventory/sv_instances.lua` |
| `Inventory:GetOwn()` | Client | `gamemode/modules/inventory/cl_inventory.lua` |
| `Inventory:GetOwned(ownerType, ownerId, typeId)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:GetOwnedList(ownerType, ownerId)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:GetPlayerInventory(ply)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:GetStash(ply)` | Server | `gamemode/modules/inventory/sv_containers.lua` |
| `Inventory:GetType(id)` | Shared | `gamemode/modules/inventory/sh_inventory.lua` |
| `Inventory:GetView(handle)` | Client | `gamemode/modules/inventory/cl_inventory.lua` |
| `Inventory:Give(target, itemId, amount, options)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:GiveOrDrop(ply, itemId, amount, options)` | Server | `gamemode/modules/inventory/sv_world.lua` |
| `Inventory:GridSize(slotSize, count)` | Client | `gamemode/modules/inventory/ui/cl_grid.lua` |
| `Inventory:Has(target, itemId, amount)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:HasBagName(bag)` | Client | `gamemode/modules/inventory/cl_inventory.lua` |
| `Inventory:HeldItems(ply)` | Server | `gamemode/modules/inventory/sv_weapons.lua` |
| `Inventory:HeldWeapon(ply, item)` | Server | `gamemode/modules/inventory/sv_weapons.lua` |
| `Inventory:Hold(ply, item, weapon)` | Server | `gamemode/modules/inventory/sv_weapons.lua` |
| `Inventory:HolderOf(inventory)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:HomeOf(item)` | Server | `gamemode/modules/inventory/sv_instances.lua` |
| `Inventory:InRange(ply, anchor)` | Server | `gamemode/modules/inventory/sv_sync.lua` |
| `Inventory:Insert(target, item)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:Inspect(steamId, callback)` | Server | `gamemode/modules/inventory/sv_inspect.lua` |
| `Inventory:InspectStored(steamId, callback)` | Server | `gamemode/modules/inventory/sv_inspect.lua` |
| `Inventory:IsBroken(durability, itemId)` | Shared | `gamemode/modules/inventory/sh_inventory.lua` |
| `Inventory:IsIssued(weapon)` | Shared | `gamemode/modules/inventory/sh_inventory.lua` |
| `Inventory:IsItemBroken(item)` | Server | `gamemode/modules/inventory/sv_operations.lua` |
| `Inventory:IsLoaded(inventory)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:IsLocked(inventory)` | Server | `gamemode/modules/inventory/sv_sync.lua` |
| `Inventory:IsOwn(ply, inventory)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:IsOwnView(view)` | Client | `gamemode/modules/inventory/cl_inventory.lua` |
| `Inventory:IsOwnerLoaded(ownerType, ownerId)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:IsShown(panel)` | Client | `gamemode/modules/inventory/ui/cl_drag.lua` |
| `Inventory:IsValidSlot(inventory, slot)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:IsViewer(ply, inventory)` | Server | `gamemode/modules/inventory/sv_sync.lua` |
| `Inventory:IsWorn(durability, itemId)` | Shared | `gamemode/modules/inventory/sh_inventory.lua` |
| `Inventory:ItemList(inventory)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:ItemOfWeapon(weapon)` | Server | `gamemode/modules/inventory/sv_weapons.lua` |
| `Inventory:LeaveInWorld(item, position, dropper)` | Server | `gamemode/modules/inventory/sv_weapons.lua` |
| `Inventory:LoadItems(pending, ids, callback)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:LoadOwner(ownerType, ownerId, callback)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:LoadPersistentContainer(entity, ownerId)` | Server | `gamemode/modules/inventory/sv_containers.lua` |
| `Inventory:LoseAllHeld(ply)` | Server | `gamemode/modules/inventory/sv_weapons.lua` |
| `Inventory:LoseHeld(item)` | Server | `gamemode/modules/inventory/sv_weapons.lua` |
| `Inventory:MergeInto(inventory, item, definition)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:MergeStacks(inventory)` | Server | `gamemode/modules/inventory/sv_sorting.lua` |
| `Inventory:MetaEquals(left, right)` | Shared | `gamemode/modules/inventory/sh_inventory.lua` |
| `Inventory:Model(inventory)` | Server | `gamemode/modules/inventory/sv_model.lua` |
| `Inventory:Move(ply, source, sourceSlot, destination, destinationSlot, amount)` | Server | `gamemode/modules/inventory/sv_operations.lua` |
| `Inventory:MoveMerge(ply, item, occupant, amount)` | Server | `gamemode/modules/inventory/sv_operations.lua` |
| `Inventory:MoveSwap(ply, item, occupant)` | Server | `gamemode/modules/inventory/sv_operations.lua` |
| `Inventory:MoveToEmpty(ply, item, destination, slot, amount)` | Server | `gamemode/modules/inventory/sv_operations.lua` |
| `Inventory:NextBagPrice()` | Client | `gamemode/modules/inventory/cl_inventory.lua` |
| `Inventory:OpenContainer(ply, entity)` | Server | `gamemode/modules/inventory/sv_containers.lua` |
| `Inventory:OpenMenu()` | Client | `gamemode/modules/inventory/ui/cl_window.lua` |
| `Inventory:OpenOwn(ply)` | Server | `gamemode/modules/inventory/sv_players.lua` |
| `Inventory:OpenStash(ply, entity)` | Server | `gamemode/modules/inventory/sv_containers.lua` |
| `Inventory:PanelSize(slotSize, chrome)` | Client | `gamemode/modules/inventory/ui/cl_panel.lua` |
| `Inventory:Park(inventory, item)` | Server | `gamemode/modules/inventory/sv_instances.lua` |
| `Inventory:PickUp(ply, entity)` | Server | `gamemode/modules/inventory/sv_world.lua` |
| `Inventory:Place(inventory, slot, item, options)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:Pour(target, item, definition)` | Server | `gamemode/modules/inventory/sv_sorting.lua` |
| `Inventory:PredictMove(source, sourceSlot, destination, destinationSlot, amount)` | Client | `gamemode/modules/inventory/cl_inventory.lua` |
| `Inventory:PutAway(ply, item, leaving)` | Server | `gamemode/modules/inventory/sv_weapons.lua` |
| `Inventory:PutAwayAll(ply, leaving)` | Server | `gamemode/modules/inventory/sv_weapons.lua` |
| `Inventory:QueueRestore(inventory)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:Recipients(inventory)` | Server | `gamemode/modules/inventory/sv_sync.lua` |
| `Inventory:Reconcile(item, weapon)` | Server | `gamemode/modules/inventory/sv_weapons.lua` |
| `Inventory:ReconcileLater(item, weapon)` | Server | `gamemode/modules/inventory/sv_weapons.lua` |
| `Inventory:RecordOf(item)` | Server | `gamemode/modules/inventory/sv_sync.lua` |
| `Inventory:Refresh(inventory)` | Server | `gamemode/modules/inventory/sv_sorting.lua` |
| `Inventory:RegisterType(id, definition)` | Shared | `gamemode/modules/inventory/sh_inventory.lua` |
| `Inventory:Rehome(inventory, ownerType, ownerId, persistent)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:Release(item)` | Server | `gamemode/modules/inventory/sv_weapons.lua` |
| `Inventory:ReleaseContainer(entity)` | Server | `gamemode/modules/inventory/sv_containers.lua` |
| `Inventory:ReleaseWorldItem(entity)` | Server | `gamemode/modules/inventory/sv_world.lua` |
| `Inventory:RemoveRestriction(id)` | Server | `gamemode/modules/inventory/sv_restrictions.lua` |
| `Inventory:RemoveViewer(ply, inventory)` | Server | `gamemode/modules/inventory/sv_sync.lua` |
| `Inventory:RenameBag(ply, bag, name)` | Server | `gamemode/modules/inventory/sv_bags.lua` |
| `Inventory:Repair(item, amount)` | Server | `gamemode/modules/inventory/sv_operations.lua` |
| `Inventory:ReplyOpenFailure(ply, problem)` | Server | `gamemode/modules/inventory/sv_containers.lua` |
| `Inventory:RequestBuyBag()` | Client | `gamemode/modules/inventory/cl_inventory.lua` |
| `Inventory:RequestClose(handle)` | Client | `gamemode/modules/inventory/cl_inventory.lua` |
| `Inventory:RequestDestroy(handle, slot)` | Client | `gamemode/modules/inventory/cl_inventory.lua` |
| `Inventory:RequestDrop(handle, slot, amount)` | Client | `gamemode/modules/inventory/cl_inventory.lua` |
| `Inventory:RequestLock(handle)` | Client | `gamemode/modules/inventory/cl_inventory.lua` |
| `Inventory:RequestMove(sourceHandle, sourceSlot, destinationHandle, destinationSlot, amount)` | Client | `gamemode/modules/inventory/cl_inventory.lua` |
| `Inventory:RequestMoveToBag(slot, bag)` | Client | `gamemode/modules/inventory/cl_inventory.lua` |
| `Inventory:RequestRenameBag(bag, name)` | Client | `gamemode/modules/inventory/cl_inventory.lua` |
| `Inventory:RequestSell(handle, slot, amount)` | Client | `gamemode/modules/inventory/cl_inventory.lua` |
| `Inventory:RequestSort(mode)` | Client | `gamemode/modules/inventory/cl_inventory.lua` |
| `Inventory:RequestSplit(handle, slot, amount)` | Client | `gamemode/modules/inventory/cl_inventory.lua` |
| `Inventory:RequestStore(class)` | Client | `gamemode/modules/inventory/cl_inventory.lua` |
| `Inventory:RequestTransfer(view, slot, target)` | Client | `gamemode/modules/inventory/cl_inventory.lua` |
| `Inventory:RequestUse(handle, slot)` | Client | `gamemode/modules/inventory/cl_inventory.lua` |
| `Inventory:Resize(inventory, slots)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:Resolve(target)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:Restore(inventory, row)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:RestoreSlot(inventory, row)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:RestoreWaiting(inventory)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:Room(inventory, definition)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:SaveInventory(inventory)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:SaveItem(item)` | Server | `gamemode/modules/inventory/sv_instances.lua` |
| `Inventory:Sell(ply, item, amount)` | Server | `gamemode/modules/inventory/sv_operations.lua` |
| `Inventory:SendSnapshot(ply, inventory)` | Server | `gamemode/modules/inventory/sv_sync.lua` |
| `Inventory:SerialFor(id)` | Server | `gamemode/modules/inventory/sv_instances.lua` |
| `Inventory:SetAmount(item, amount)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:SetBags(ply, bags)` | Server | `gamemode/modules/inventory/sv_bags.lua` |
| `Inventory:SetContainerLocked(entity, locked)` | Server | `gamemode/modules/inventory/sv_containers.lua` |
| `Inventory:SetIssued(weapon, issued)` | Server | `gamemode/modules/inventory/sv_weapons.lua` |
| `Inventory:SetMeta(item, key, value)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:SettleDeath(ply)` | Server | `gamemode/modules/inventory/sv_weapons.lua` |
| `Inventory:Snapshot(inventory)` | Server | `gamemode/modules/inventory/sv_sync.lua` |
| `Inventory:Sort(inventory, mode)` | Server | `gamemode/modules/inventory/sv_sorting.lua` |
| `Inventory:SpawnItem(itemId, amount, position, options)` | Server | `gamemode/modules/inventory/sv_world.lua` |
| `Inventory:SpawnWorldItem(item, position, dropper)` | Server | `gamemode/modules/inventory/sv_world.lua` |
| `Inventory:SpillItems(inventory, position)` | Server | `gamemode/modules/inventory/sv_world.lua` |
| `Inventory:Split(item, amount)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:SplitStack(ply, item, amount)` | Server | `gamemode/modules/inventory/sv_operations.lua` |
| `Inventory:StorageSize(slotSize, slots)` | Client | `gamemode/modules/inventory/ui/cl_storage.lua` |
| `Inventory:Store(ply, weapon)` | Server | `gamemode/modules/inventory/sv_weapons.lua` |
| `Inventory:StoreByClass(ply, class)` | Server | `gamemode/modules/inventory/sv_requests.lua` |
| `Inventory:SyncBags(ply)` | Server | `gamemode/modules/inventory/sv_bags.lua` |
| `Inventory:SyncLock(inventory)` | Server | `gamemode/modules/inventory/sv_sync.lua` |
| `Inventory:SyncSlot(inventory, slot)` | Server | `gamemode/modules/inventory/sv_sync.lua` |
| `Inventory:Take(target, itemId, amount, options)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:TakeFrom(inventory, itemId, remaining)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:TakeHeld(ply, itemId, remaining)` | Server | `gamemode/modules/inventory/sv_weapons.lua` |
| `Inventory:TakeOne(item)` | Server | `gamemode/modules/inventory/sv_weapons.lua` |
| `Inventory:ToggleContainerLock(ply, inventory)` | Server | `gamemode/modules/inventory/sv_containers.lua` |
| `Inventory:ToggleMenu()` | Client | `gamemode/modules/inventory/ui/cl_window.lua` |
| `Inventory:Touch(item)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:Track(item)` | Server | `gamemode/modules/inventory/sv_instances.lua` |
| `Inventory:Trash(ply, item)` | Server | `gamemode/modules/inventory/sv_operations.lua` |
| `Inventory:TypeName(typeId)` | Client | `gamemode/modules/inventory/ui/cl_actions.lua` |
| `Inventory:TypeSlots(id, meta)` | Shared | `gamemode/modules/inventory/sh_inventory.lua` |
| `Inventory:TypeWeight(id)` | Shared | `gamemode/modules/inventory/sh_inventory.lua` |
| `Inventory:UnitsByWeight(maxWeight, weight, unitWeight)` | Shared | `gamemode/modules/inventory/sh_inventory.lua` |
| `Inventory:Unload(inventory)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:UnloadOwner(ownerType, ownerId)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:Untrack(item)` | Server | `gamemode/modules/inventory/sv_instances.lua` |
| `Inventory:UpdateWeight(inventory)` | Server | `gamemode/modules/inventory/sv_inventory.lua` |
| `Inventory:Use(ply, item)` | Server | `gamemode/modules/inventory/sv_operations.lua` |
| `Inventory:UsedSlots(view, first, last)` | Client | `gamemode/modules/inventory/cl_inventory.lua` |
| `Inventory:ViewWeight(view)` | Client | `gamemode/modules/inventory/cl_inventory.lua` |
| `Inventory:WeaponExists(class)` | Server | `gamemode/modules/inventory/sv_weapons.lua` |
| `Inventory:WeightOf(item)` | Server | `gamemode/modules/inventory/sv_instances.lua` |
| `Inventory:WielderOf(item)` | Server | `gamemode/modules/inventory/sv_weapons.lua` |
| `Inventory:WorldItemCount()` | Server | `gamemode/modules/inventory/sv_world.lua` |
| `Inventory:WorldItemsOf(steamId)` | Server | `gamemode/modules/inventory/sv_world.lua` |
| `Inventory:WriteItem(item, inventory, slot)` | Server | `gamemode/modules/inventory/sv_instances.lua` |

## DarkRP.Items

| Function | Realm | Defined in |
| --- | --- | --- |
| `Items:CanSell(definition)` | Shared | `gamemode/modules/inventory/sh_items.lua` |
| `Items:ForWeapon(class)` | Shared | `gamemode/modules/inventory/sh_items.lua` |
| `Items:GenerateWeapon(class)` | Shared | `gamemode/modules/inventory/sh_items.lua` |
| `Items:GenerateWeapons()` | Shared | `gamemode/modules/inventory/sh_items.lua` |
| `Items:Get(id)` | Shared | `gamemode/modules/inventory/sh_items.lua` |
| `Items:GetAll()` | Shared | `gamemode/modules/inventory/sh_items.lua` |
| `Items:GetCategoryName(definition)` | Shared | `gamemode/modules/inventory/sh_items.lua` |
| `Items:GetDescription(item)` | Shared | `gamemode/modules/inventory/sh_items.lua` |
| `Items:GetName(item)` | Shared | `gamemode/modules/inventory/sh_items.lua` |
| `Items:GetPrice(id, ply, context)` | Shared | `gamemode/modules/inventory/sh_items.lua` |
| `Items:GetRarity(id)` | Shared | `gamemode/modules/inventory/sh_items.lua` |
| `Items:GetSellValue(id)` | Shared | `gamemode/modules/inventory/sh_items.lua` |
| `Items:GetValue(id)` | Shared | `gamemode/modules/inventory/sh_items.lua` |
| `Items:Register(id, definition)` | Shared | `gamemode/modules/inventory/sh_items.lua` |
| `Items:RegisterRarity(id, definition)` | Shared | `gamemode/modules/inventory/sh_items.lua` |
| `Items:Remove(id)` | Shared | `gamemode/modules/inventory/sh_items.lua` |
| `Items:SellPrice(definition, amount)` | Shared | `gamemode/modules/inventory/sh_items.lua` |
| `Items:UseLabel(definition)` | Shared | `gamemode/modules/inventory/sh_items.lua` |

## DarkRP.Jobs

| Function | Realm | Defined in |
| --- | --- | --- |
| `Jobs:AddSpawn(jobId, position, yaw)` | Server | `gamemode/modules/jobs/sv_spawns.lua` |
| `Jobs:Announce(ply, job)` | Server | `gamemode/modules/jobs/sv_jobs.lua` |
| `Jobs:ApplyModel(ply)` | Server | `gamemode/modules/jobs/sv_loadout.lua` |
| `Jobs:Assign(ply, job, options)` | Server | `gamemode/modules/jobs/sv_jobs.lua` |
| `Jobs:Ban(identity, jobId, options)` | Server | `gamemode/modules/jobs/sv_bans.lua` |
| `Jobs:CanBecome(ply, job, options)` | Server | `gamemode/modules/jobs/sv_jobs.lua` |
| `Jobs:CanDemote(actor, target, reason)` | Server | `gamemode/modules/jobs/sv_demote.lua` |
| `Jobs:CanGrantLicense(ply)` | Server | `gamemode/modules/jobs/sv_license.lua` |
| `Jobs:CanRequestLicense(ply, issuer)` | Server | `gamemode/modules/jobs/sv_license_votes.lua` |
| `Jobs:CanVoteLicense(actor, target, reason)` | Server | `gamemode/modules/jobs/sv_license_votes.lua` |
| `Jobs:CategoryName(category)` | Shared | `gamemode/modules/jobs/sh_jobs.lua` |
| `Jobs:ChooseModel(ply, job, index)` | Server | `gamemode/modules/jobs/sv_jobs.lua` |
| `Jobs:ClearSpawns(jobId)` | Server | `gamemode/modules/jobs/sv_spawns.lua` |
| `Jobs:Commands(job)` | Shared | `gamemode/modules/jobs/sh_jobs.lua` |
| `Jobs:Count(id)` | Shared | `gamemode/modules/jobs/sh_jobs.lua` |
| `Jobs:Demote(target, options)` | Server | `gamemode/modules/jobs/sv_demote.lua` |
| `Jobs:DescribeProblem(problem, detail)` | Server | `gamemode/modules/jobs/sv_jobs.lua` |
| `Jobs:Equip(ply, strip)` | Server | `gamemode/modules/jobs/sv_loadout.lua` |
| `Jobs:Find(text)` | Shared | `gamemode/modules/jobs/sh_jobs.lua` |
| `Jobs:FinishDemoteVote(actor, target, job, reason, passed)` | Server | `gamemode/modules/jobs/sv_demote.lua` |
| `Jobs:FinishJobVote(ply, job, passed)` | Server | `gamemode/modules/jobs/sv_jobs.lua` |
| `Jobs:FinishLicenseRequest(ply, issuer, passed)` | Server | `gamemode/modules/jobs/sv_license_votes.lua` |
| `Jobs:FinishLicenseVote(actor, target, passed)` | Server | `gamemode/modules/jobs/sv_license_votes.lua` |
| `Jobs:Get(id)` | Shared | `gamemode/modules/jobs/sh_jobs.lua` |
| `Jobs:GetAll()` | Shared | `gamemode/modules/jobs/sh_jobs.lua` |
| `Jobs:GetBans(identity, callback)` | Server | `gamemode/modules/jobs/sv_bans.lua` |
| `Jobs:GetByTeam(teamIndex)` | Shared | `gamemode/modules/jobs/sh_jobs.lua` |
| `Jobs:GetCategories()` | Shared | `gamemode/modules/jobs/sh_jobs.lua` |
| `Jobs:GetCategory(id)` | Shared | `gamemode/modules/jobs/sh_jobs.lua` |
| `Jobs:GetDefault()` | Shared | `gamemode/modules/jobs/sh_jobs.lua` |
| `Jobs:GetSpawns(jobId)` | Server | `gamemode/modules/jobs/sv_spawns.lua` |
| `Jobs:GiveWeapon(ply, class)` | Server | `gamemode/modules/jobs/sv_loadout.lua` |
| `Jobs:HasFlag(ply, flag)` | Shared | `gamemode/modules/jobs/sh_jobs.lua` |
| `Jobs:HasLicense(ply)` | Shared | `gamemode/modules/jobs/sh_jobs.lua` |
| `Jobs:Initialize(ply)` | Server | `gamemode/modules/jobs/sv_jobs.lua` |
| `Jobs:IsBanned(ply, jobId)` | Server | `gamemode/modules/jobs/sv_bans.lua` |
| `Jobs:IsFull(job)` | Shared | `gamemode/modules/jobs/sh_jobs.lua` |
| `Jobs:IsLoadoutWeapon(ply, class)` | Server | `gamemode/modules/jobs/sv_loadout.lua` |
| `Jobs:IsWeaponAvailable(class)` | Server | `gamemode/modules/jobs/sv_loadout.lua` |
| `Jobs:LicenseIssuers()` | Server | `gamemode/modules/jobs/sv_license.lua` |
| `Jobs:LicenseTarget(ply, named)` | Server | `gamemode/modules/jobs/sv_license.lua` |
| `Jobs:Limit(job)` | Shared | `gamemode/modules/jobs/sh_jobs.lua` |
| `Jobs:LoadSpawns()` | Server | `gamemode/modules/jobs/sv_spawns.lua` |
| `Jobs:MissingPlaytime(ply, job)` | Shared | `gamemode/modules/jobs/sh_jobs.lua` |
| `Jobs:ModelFor(ply, job)` | Server | `gamemode/modules/jobs/sv_loadout.lua` |
| `Jobs:NextModel(id)` | Client | `gamemode/modules/jobs/cl_jobs.lua` |
| `Jobs:Of(ply)` | Shared | `gamemode/modules/jobs/sh_jobs.lua` |
| `Jobs:Pay(ply)` | Server | `gamemode/modules/jobs/sv_payday.lua` |
| `Jobs:Payday()` | Server | `gamemode/modules/jobs/sv_payday.lua` |
| `Jobs:PickSpawn(ply, job)` | Server | `gamemode/modules/jobs/sv_spawns.lua` |
| `Jobs:Refit(ply)` | Server | `gamemode/modules/jobs/sv_jobs.lua` |
| `Jobs:RefreshLicense(ply, job)` | Server | `gamemode/modules/jobs/sv_jobs.lua` |
| `Jobs:Register(id, definition)` | Shared | `gamemode/modules/jobs/sh_jobs.lua` |
| `Jobs:RegisterCategory(id, definition)` | Shared | `gamemode/modules/jobs/sh_jobs.lua` |
| `Jobs:Remove(id)` | Shared | `gamemode/modules/jobs/sh_jobs.lua` |
| `Jobs:Request(ply, id)` | Server | `gamemode/modules/jobs/sv_jobs.lua` |
| `Jobs:RequestJob(id)` | Client | `gamemode/modules/jobs/cl_jobs.lua` |
| `Jobs:RequestLicense(ply, issuer)` | Server | `gamemode/modules/jobs/sv_license_votes.lua` |
| `Jobs:RequestModel(id, index)` | Client | `gamemode/modules/jobs/cl_jobs.lua` |
| `Jobs:SalaryOf(ply)` | Server | `gamemode/modules/jobs/sv_payday.lua` |
| `Jobs:SetJob(ply, id, options)` | Server | `gamemode/modules/jobs/sv_jobs.lua` |
| `Jobs:SetLicense(ply, granted, actor)` | Server | `gamemode/modules/jobs/sv_license.lua` |
| `Jobs:SetSpawn(jobId, position, yaw)` | Server | `gamemode/modules/jobs/sv_spawns.lua` |
| `Jobs:StartDemoteVote(actor, target, reason)` | Server | `gamemode/modules/jobs/sv_demote.lua` |
| `Jobs:StartJobVote(ply, job)` | Server | `gamemode/modules/jobs/sv_jobs.lua` |
| `Jobs:StartLicenseVote(actor, target, reason)` | Server | `gamemode/modules/jobs/sv_license_votes.lua` |
| `Jobs:StateOf(ply)` | Server | `gamemode/modules/jobs/sv_jobs.lua` |
| `Jobs:Unban(identity, jobId, options)` | Server | `gamemode/modules/jobs/sv_bans.lua` |
| `Jobs:Unindex(job)` | Shared | `gamemode/modules/jobs/sh_jobs.lua` |
| `Jobs:UseSpawn(ply)` | Server | `gamemode/modules/jobs/sv_spawns.lua` |
| `Jobs:WithFlag(flag)` | Shared | `gamemode/modules/jobs/sh_jobs.lua` |

## DarkRP.Lottery

| Function | Realm | Defined in |
| --- | --- | --- |
| `Lottery:Award(lottery)` | Server | `gamemode/modules/lottery/sv_lottery.lua` |
| `Lottery:CanStart(ply, cost)` | Server | `gamemode/modules/lottery/sv_lottery.lua` |
| `Lottery:Enter(ply)` | Server | `gamemode/modules/lottery/sv_lottery.lua` |
| `Lottery:Finish(lottery, cancelled)` | Server | `gamemode/modules/lottery/sv_lottery.lua` |
| `Lottery:GetCurrent()` | Server | `gamemode/modules/lottery/sv_lottery.lua` |
| `Lottery:IsRunning()` | Server | `gamemode/modules/lottery/sv_lottery.lua` |
| `Lottery:MayStart(ply)` | Server | `gamemode/modules/lottery/sv_lottery.lua` |
| `Lottery:PayWinner(lottery, prize)` | Server | `gamemode/modules/lottery/sv_lottery.lua` |
| `Lottery:Refund(lottery)` | Server | `gamemode/modules/lottery/sv_lottery.lua` |
| `Lottery:Start(ply, cost)` | Server | `gamemode/modules/lottery/sv_lottery.lua` |
| `Lottery:Withdraw(ply)` | Server | `gamemode/modules/lottery/sv_lottery.lua` |

## DarkRP.Market

| Function | Realm | Defined in |
| --- | --- | --- |
| `Market:Buy(ply, id)` | Server | `gamemode/modules/market/sv_market.lua` |
| `Market:CanBuy(ply, entry)` | Server | `gamemode/modules/market/sv_market.lua` |
| `Market:CheapestUnitPrice(itemId)` | Shared | `gamemode/modules/market/sh_market.lua` |
| `Market:CountOwned(ply, entry)` | Server | `gamemode/modules/market/sv_market.lua` |
| `Market:Get(id)` | Shared | `gamemode/modules/market/sh_market.lua` |
| `Market:GetAll()` | Shared | `gamemode/modules/market/sh_market.lua` |
| `Market:GetBasePrice(entry)` | Shared | `gamemode/modules/market/sh_market.lua` |
| `Market:GetName(entry)` | Shared | `gamemode/modules/market/sh_market.lua` |
| `Market:GetPrice(entry, ply)` | Shared | `gamemode/modules/market/sh_market.lua` |
| `Market:IsAllowed(ply, entry)` | Shared | `gamemode/modules/market/sh_market.lua` |
| `Market:ItemFor(entry)` | Server | `gamemode/modules/market/sv_delivery.lua` |
| `Market:ItemIdOf(entry)` | Shared | `gamemode/modules/market/sh_market.lua` |
| `Market:Register(id, definition)` | Shared | `gamemode/modules/market/sh_market.lua` |
| `Market:RegisterDelivery(kind, delivery)` | Server | `gamemode/modules/market/sv_market.lua` |
| `Market:Remove(id)` | Shared | `gamemode/modules/market/sh_market.lua` |
| `Market:Request(ply, id)` | Server | `gamemode/modules/market/sv_market.lua` |
| `Market:RequestBuy(id)` | Client | `gamemode/modules/market/cl_market.lua` |
| `Market:Track(ply, entry, entity)` | Server | `gamemode/modules/market/sv_market.lua` |
| `Market:Visible(ply)` | Shared | `gamemode/modules/market/sh_market.lua` |

## DarkRP.Notify

| Function | Realm | Defined in |
| --- | --- | --- |
| `Notify:Activate(toast)` | Client | `gamemode/modules/notifications/cl_notify.lua` |
| `Notify:Advance()` | Client | `gamemode/modules/notifications/cl_notify.lua` |
| `Notify:Broadcast(options)` | Server | `gamemode/modules/notifications/sv_notify.lua` |
| `Notify:Clear()` | Client | `gamemode/modules/notifications/cl_notify.lua` |
| `Notify:Error(target, phrase, ...)` | Server | `gamemode/modules/notifications/sv_notify.lua` |
| `Notify:Find(key)` | Client | `gamemode/modules/notifications/cl_notify.lua` |
| `Notify:Info(target, phrase, ...)` | Server | `gamemode/modules/notifications/sv_notify.lua` |
| `Notify:Merge(toast, text, amount, duration)` | Client | `gamemode/modules/notifications/cl_notify.lua` |
| `Notify:Money(target, amount, phrase, ...)` | Server | `gamemode/modules/notifications/sv_notify.lua` |
| `Notify:Push(options)` | Client | `gamemode/modules/notifications/cl_notify.lua` |
| `Notify:Remember(toast)` | Client | `gamemode/modules/notifications/cl_notify.lua` |
| `Notify:Send(target, options)` | Server | `gamemode/modules/notifications/sv_notify.lua` |
| `Notify:Success(target, phrase, ...)` | Server | `gamemode/modules/notifications/sv_notify.lua` |
| `Notify:Warning(target, phrase, ...)` | Server | `gamemode/modules/notifications/sv_notify.lua` |

## DarkRP.Ownership

| Function | Realm | Defined in |
| --- | --- | --- |
| `Ownership:CanTouch(entity, action)` | Client | `gamemode/modules/dpp/cl_ownership.lua` |
| `Ownership:ClearOwner(entity)` | Server | `gamemode/modules/dpp/sv_ownership.lua` |
| `Ownership:Count(identity, kind)` | Server | `gamemode/modules/dpp/sv_ownership.lua` |
| `Ownership:GetEntities(identity, kind)` | Server | `gamemode/modules/dpp/sv_ownership.lua` |
| `Ownership:GetKind(entity)` | Server | `gamemode/modules/dpp/sv_ownership.lua` |
| `Ownership:GetOwner(entity)` | Server | `gamemode/modules/dpp/sv_ownership.lua` |
| `Ownership:GetOwnerName(entity)` | Client, Server | `gamemode/modules/dpp/cl_ownership.lua` |
| `Ownership:IsOwner(ply, entity)` | Server | `gamemode/modules/dpp/sv_ownership.lua` |
| `Ownership:Lookup(entity)` | Client | `gamemode/modules/dpp/cl_ownership.lua` |
| `Ownership:NameOf(steamId)` | Server | `gamemode/modules/dpp/sv_ownership.lua` |
| `Ownership:Owners()` | Server | `gamemode/modules/dpp/sv_ownership.lua` |
| `Ownership:PublishCount(steamId)` | Server | `gamemode/modules/dpp/sv_ownership.lua` |
| `Ownership:SetOwner(entity, owner, kind)` | Server | `gamemode/modules/dpp/sv_ownership.lua` |
| `Ownership:Summary(identity)` | Server | `gamemode/modules/dpp/sv_ownership.lua` |

## DarkRP.Permissions

| Function | Realm | Defined in |
| --- | --- | --- |
| `Permissions:AddToGroup(identity, groupId, options)` | Server | `gamemode/modules/permissions/sv_store.lua` |
| `Permissions:AfterMembershipChange(steamId)` | Server | `gamemode/modules/permissions/sv_store.lua` |
| `Permissions:CanTarget(actor, target)` | Shared | `gamemode/modules/permissions/sh_permissions.lua` |
| `Permissions:Candidates(node)` | Shared | `gamemode/modules/permissions/sh_permissions.lua` |
| `Permissions:CreateGroup(id, definition, options)` | Server | `gamemode/modules/permissions/sv_store.lua` |
| `Permissions:DeleteGroup(id, options)` | Server | `gamemode/modules/permissions/sv_store.lua` |
| `Permissions:Describe(identity, callback)` | Server | `gamemode/modules/permissions/sv_store.lua` |
| `Permissions:Evaluate(record, node)` | Server | `gamemode/modules/permissions/sv_permissions.lua` |
| `Permissions:GetGroup(id)` | Shared | `gamemode/modules/permissions/sh_permissions.lua` |
| `Permissions:GetGroups()` | Shared | `gamemode/modules/permissions/sh_permissions.lua` |
| `Permissions:GetNode(id)` | Shared | `gamemode/modules/permissions/sh_permissions.lua` |
| `Permissions:GetPrimaryGroup(ply)` | Shared | `gamemode/modules/permissions/sh_permissions.lua` |
| `Permissions:GetRecord(identity)` | Server | `gamemode/modules/permissions/sv_permissions.lua` |
| `Permissions:GetWeight(ply)` | Shared | `gamemode/modules/permissions/sh_permissions.lua` |
| `Permissions:Grant(identity, node, options)` | Server | `gamemode/modules/permissions/sv_store.lua` |
| `Permissions:Granted(ply)` | Server | `gamemode/modules/permissions/sv_permissions.lua` |
| `Permissions:GroupInherits(groupId, ancestorId)` | Shared | `gamemode/modules/permissions/sh_permissions.lua` |
| `Permissions:GroupList()` | Server | `gamemode/modules/permissions/sv_permissions.lua` |
| `Permissions:GroupVerdict(groupId, node, candidates)` | Server | `gamemode/modules/permissions/sv_permissions.lua` |
| `Permissions:Has(ply, node)` | Client, Server | `gamemode/modules/permissions/cl_permissions.lua` |
| `Permissions:InvalidateAll()` | Server | `gamemode/modules/permissions/sv_permissions.lua` |
| `Permissions:IsProtectedGroup(id)` | Server | `gamemode/modules/permissions/sv_store.lua` |
| `Permissions:LoadGroups(done)` | Server | `gamemode/modules/permissions/sv_store.lua` |
| `Permissions:LoadRecord(steamId, callback)` | Server | `gamemode/modules/permissions/sv_store.lua` |
| `Permissions:OnlinePlayer(steamId)` | Server | `gamemode/modules/permissions/sv_permissions.lua` |
| `Permissions:Outranks(actor, identity, callback)` | Server | `gamemode/modules/permissions/sv_permissions.lua` |
| `Permissions:OverrideVerdict(record, candidates, now)` | Server | `gamemode/modules/permissions/sv_permissions.lua` |
| `Permissions:PrimaryOf(record)` | Server | `gamemode/modules/permissions/sv_permissions.lua` |
| `Permissions:Refresh(ply)` | Server | `gamemode/modules/permissions/sv_permissions.lua` |
| `Permissions:RegisterNode(id, definition)` | Shared | `gamemode/modules/permissions/sh_permissions.lua` |
| `Permissions:RemoveExpired(steamId, record, now)` | Server | `gamemode/modules/permissions/sv_store.lua` |
| `Permissions:RemoveFromGroup(identity, groupId, options)` | Server | `gamemode/modules/permissions/sv_store.lua` |
| `Permissions:Revoke(identity, node, options)` | Server | `gamemode/modules/permissions/sv_store.lua` |
| `Permissions:SaveGroup(group)` | Server | `gamemode/modules/permissions/sv_store.lua` |
| `Permissions:SeedGroups()` | Server | `gamemode/modules/permissions/sv_store.lua` |
| `Permissions:SetGroup(identity, groupId, options)` | Server | `gamemode/modules/permissions/sv_store.lua` |
| `Permissions:SetGroupPermission(groupId, node, allow, options)` | Server | `gamemode/modules/permissions/sv_store.lua` |
| `Permissions:StoredWeight(record)` | Server | `gamemode/modules/permissions/sv_permissions.lua` |
| `Permissions:Sweep()` | Server | `gamemode/modules/permissions/sv_permissions.lua` |
| `Permissions:Sync(ply)` | Server | `gamemode/modules/permissions/sv_permissions.lua` |
| `Permissions:SyncGroups(target)` | Server | `gamemode/modules/permissions/sv_permissions.lua` |
| `Permissions:UpdateGroup(id, changes, options)` | Server | `gamemode/modules/permissions/sv_store.lua` |
| `Permissions:WeightOf(identity, callback)` | Server | `gamemode/modules/permissions/sv_permissions.lua` |

## DarkRP.PlayerData

| Function | Realm | Defined in |
| --- | --- | --- |
| `PlayerData:ApplyName(ply, name)` | Server | `gamemode/modules/playerdata/sv_names.lua` |
| `PlayerData:Begin(ply)` | Server | `gamemode/modules/playerdata/sv_playerdata.lua` |
| `PlayerData:End(ply)` | Server | `gamemode/modules/playerdata/sv_playerdata.lua` |
| `PlayerData:Fail(ply, session, reason)` | Server | `gamemode/modules/playerdata/sv_playerdata.lua` |
| `PlayerData:Finish(ply, session)` | Server | `gamemode/modules/playerdata/sv_playerdata.lua` |
| `PlayerData:Get(ply, key, default)` | Server | `gamemode/modules/playerdata/sv_playerdata.lua` |
| `PlayerData:GetOnline(steamId)` | Server | `gamemode/modules/playerdata/sv_playerdata.lua` |
| `PlayerData:GetPlaytime(ply)` | Shared, Server | `gamemode/modules/playerdata/sh_playtime.lua` |
| `PlayerData:GetProfile(ply)` | Server | `gamemode/modules/playerdata/sv_playerdata.lua` |
| `PlayerData:GetSession(ply)` | Server | `gamemode/modules/playerdata/sv_playerdata.lua` |
| `PlayerData:GetStored(steamId, key, callback)` | Server | `gamemode/modules/playerdata/sv_playerdata.lua` |
| `PlayerData:HasSession(steamId)` | Server | `gamemode/modules/playerdata/sv_playerdata.lua` |
| `PlayerData:IsLoaded(ply)` | Server | `gamemode/modules/playerdata/sv_playerdata.lua` |
| `PlayerData:IsNew(ply)` | Server | `gamemode/modules/playerdata/sv_playerdata.lua` |
| `PlayerData:IsReady(ply)` | Server | `gamemode/modules/playerdata/sv_playerdata.lua` |
| `PlayerData:Lookup(steamId, callback)` | Server | `gamemode/modules/playerdata/sv_playerdata.lua` |
| `PlayerData:PublishPlaytime(ply)` | Server | `gamemode/modules/playerdata/sv_playtime.lua` |
| `PlayerData:RegisterLoader(id, run)` | Server | `gamemode/modules/playerdata/sv_playerdata.lua` |
| `PlayerData:Release(steamId)` | Server | `gamemode/modules/playerdata/sv_playerdata.lua` |
| `PlayerData:RunLoaders(ply, session)` | Server | `gamemode/modules/playerdata/sv_playerdata.lua` |
| `PlayerData:SaveProfile(session)` | Server | `gamemode/modules/playerdata/sv_playerdata.lua` |
| `PlayerData:Search(text, callback)` | Server | `gamemode/modules/playerdata/sv_playerdata.lua` |
| `PlayerData:Set(ply, key, value)` | Server | `gamemode/modules/playerdata/sv_playerdata.lua` |
| `PlayerData:SetName(ply, name, callback)` | Server | `gamemode/modules/playerdata/sv_names.lua` |
| `PlayerData:SetPlaytime(ply, seconds)` | Server | `gamemode/modules/playerdata/sv_playtime.lua` |
| `PlayerData:TryReady(ply, session)` | Server | `gamemode/modules/playerdata/sv_playerdata.lua` |
| `PlayerData:ValidateName(ply, name)` | Server | `gamemode/modules/playerdata/sv_names.lua` |
| `PlayerData:WhenLoaded(ply, callback)` | Server | `gamemode/modules/playerdata/sv_playerdata.lua` |

## DarkRP.Police

| Function | Realm | Defined in |
| --- | --- | --- |
| `Police:AddJailPosition(position)` | Server | `gamemode/modules/police/sv_jail.lua` |
| `Police:AddLaw(text, actor)` | Server | `gamemode/modules/police/sv_laws.lua` |
| `Police:Arrest(target, officer, duration, reason)` | Server | `gamemode/modules/police/sv_arrest.lua` |
| `Police:CanArrest(officer, target)` | Server | `gamemode/modules/police/sv_arrest.lua` |
| `Police:CanInspect(officer, target)` | Server | `gamemode/modules/police/sv_search.lua` |
| `Police:CanRelease(ply)` | Shared | `gamemode/modules/police/sh_police.lua` |
| `Police:ClearJailPositions()` | Server | `gamemode/modules/police/sv_jail.lua` |
| `Police:ClearWanted(target, officer)` | Server | `gamemode/modules/police/sv_wanted.lua` |
| `Police:Confiscate(officer, target)` | Server | `gamemode/modules/police/sv_search.lua` |
| `Police:EndLockdown(actor)` | Server | `gamemode/modules/police/sv_laws.lua` |
| `Police:ExpireFine(target, fine)` | Server | `gamemode/modules/police/sv_search.lua` |
| `Police:FindMayor()` | Server | `gamemode/modules/police/sv_wanted.lua` |
| `Police:Fine(officer, target, amount, reason)` | Server | `gamemode/modules/police/sv_search.lua` |
| `Police:GetJailPosition()` | Server | `gamemode/modules/police/sv_jail.lua` |
| `Police:GetLaws()` | Shared | `gamemode/modules/police/sh_police.lua` |
| `Police:GetWantedReason(ply)` | Shared | `gamemode/modules/police/sh_police.lua` |
| `Police:HasWarrant(ply)` | Shared | `gamemode/modules/police/sh_police.lua` |
| `Police:InRange(officer, target)` | Shared | `gamemode/modules/police/sh_police.lua` |
| `Police:IsArrested(ply)` | Shared | `gamemode/modules/police/sh_police.lua` |
| `Police:IsLockdown()` | Shared | `gamemode/modules/police/sh_police.lua` |
| `Police:IsMayor(ply)` | Shared | `gamemode/modules/police/sh_police.lua` |
| `Police:IsOfficer(ply)` | Shared | `gamemode/modules/police/sh_police.lua` |
| `Police:IsWanted(ply)` | Shared | `gamemode/modules/police/sh_police.lua` |
| `Police:IssueWarrant(target, officer, reason)` | Server | `gamemode/modules/police/sv_wanted.lua` |
| `Police:LoadJailPositions()` | Server | `gamemode/modules/police/sv_jail.lua` |
| `Police:MayArrest(officer, target)` | Shared | `gamemode/modules/police/sh_police.lua` |
| `Police:PayFine(target)` | Server | `gamemode/modules/police/sv_search.lua` |
| `Police:Release(target, officer)` | Server | `gamemode/modules/police/sv_arrest.lua` |
| `Police:RemoveLaw(index, actor)` | Server | `gamemode/modules/police/sv_laws.lua` |
| `Police:RequestArrest(officer, target, duration, reason)` | Server | `gamemode/modules/police/sv_requests.lua` |
| `Police:RequestConfiscate(officer, target)` | Server | `gamemode/modules/police/sv_requests.lua` |
| `Police:RequestFine(officer, target, amount, reason)` | Server | `gamemode/modules/police/sv_requests.lua` |
| `Police:RequestPayFine(target)` | Server | `gamemode/modules/police/sv_requests.lua` |
| `Police:RequestRelease(officer, target)` | Server | `gamemode/modules/police/sv_requests.lua` |
| `Police:RequestSearch(officer, target)` | Server | `gamemode/modules/police/sv_requests.lua` |
| `Police:RequestUnwanted(officer, target)` | Server | `gamemode/modules/police/sv_requests.lua` |
| `Police:RequestWanted(officer, target, reason)` | Server | `gamemode/modules/police/sv_requests.lua` |
| `Police:RequestWarrant(officer, target, reason)` | Server | `gamemode/modules/police/sv_wanted.lua` |
| `Police:RequestWarrantFor(officer, target, reason)` | Server | `gamemode/modules/police/sv_requests.lua` |
| `Police:ResetLaws(actor)` | Server | `gamemode/modules/police/sv_laws.lua` |
| `Police:Resume(ply)` | Server | `gamemode/modules/police/sv_arrest.lua` |
| `Police:RevokeWarrant(target)` | Server | `gamemode/modules/police/sv_wanted.lua` |
| `Police:Search(officer, target)` | Server | `gamemode/modules/police/sv_search.lua` |
| `Police:SetWanted(target, officer, reason)` | Server | `gamemode/modules/police/sv_wanted.lua` |
| `Police:StartLockdown(actor)` | Server | `gamemode/modules/police/sv_laws.lua` |

## DarkRP.Preferences

| Function | Realm | Defined in |
| --- | --- | --- |
| `Preferences:Announce(key, value, ply)` | Shared | `gamemode/modules/preferences/sh_preferences.lua` |
| `Preferences:Apply(key, value)` | Client | `gamemode/modules/preferences/cl_preferences.lua` |
| `Preferences:Categories()` | Shared | `gamemode/modules/preferences/sh_preferences.lua` |
| `Preferences:Define(key, definition)` | Shared | `gamemode/modules/preferences/sh_preferences.lua` |
| `Preferences:Get(key)` | Client, Server | `gamemode/modules/preferences/cl_preferences.lua` |
| `Preferences:GetDefinition(key)` | Shared | `gamemode/modules/preferences/sh_preferences.lua` |
| `Preferences:Normalize(key, value)` | Shared | `gamemode/modules/preferences/sh_preferences.lua` |
| `Preferences:Reset(key)` | Client | `gamemode/modules/preferences/cl_preferences.lua` |
| `Preferences:Set(key, value)` | Client, Server | `gamemode/modules/preferences/cl_preferences.lua` |
| `Preferences:Store(ply, key, value)` | Server | `gamemode/modules/preferences/sv_preferences.lua` |
| `Preferences:Sync(ply)` | Server | `gamemode/modules/preferences/sv_preferences.lua` |
| `Preferences:Unwatch(key, id)` | Shared | `gamemode/modules/preferences/sh_preferences.lua` |
| `Preferences:Watch(key, id, callback)` | Shared | `gamemode/modules/preferences/sh_preferences.lua` |

## DarkRP.Property

| Function | Realm | Defined in |
| --- | --- | --- |
| `Property:AddCoOwner(owner, entity, target)` | Server | `gamemode/modules/property/sv_property.lua` |
| `Property:ApplySettings(row)` | Server | `gamemode/modules/property/sv_persistence.lua` |
| `Property:Assign(ply, entity, paid)` | Server | `gamemode/modules/property/sv_property.lua` |
| `Property:Buy(ply, entity)` | Server | `gamemode/modules/property/sv_property.lua` |
| `Property:CanBuy(ply, entity)` | Server | `gamemode/modules/property/sv_property.lua` |
| `Property:CollectTax()` | Server | `gamemode/modules/property/sv_tax.lua` |
| `Property:CountOwned(ply)` | Server | `gamemode/modules/property/sv_property.lua` |
| `Property:Foreclose(ply, owned)` | Server | `gamemode/modules/property/sv_tax.lua` |
| `Property:GetGroup(entity)` | Shared | `gamemode/modules/property/sh_property.lua` |
| `Property:GetGroupDefinition(id)` | Shared | `gamemode/modules/property/sh_property.lua` |
| `Property:GetOwner(entity)` | Client, Server | `gamemode/modules/property/cl_property.lua` |
| `Property:GetPrice(entity, ply)` | Shared | `gamemode/modules/property/sh_property.lua` |
| `Property:GetPriceMinor(entity, ply)` | Shared | `gamemode/modules/property/sh_property.lua` |
| `Property:GetRecord(entity)` | Shared | `gamemode/modules/property/sh_property.lua` |
| `Property:GetTitle(entity)` | Shared | `gamemode/modules/property/sh_property.lua` |
| `Property:HasKeys(ply, entity)` | Shared | `gamemode/modules/property/sh_property.lua` |
| `Property:InRange(ply, entity)` | Shared | `gamemode/modules/property/sh_property.lua` |
| `Property:IsCoOwner(ply, entity)` | Client, Server | `gamemode/modules/property/cl_property.lua` |
| `Property:IsDoor(entity)` | Shared | `gamemode/modules/property/sh_property.lua` |
| `Property:IsForSale(entity)` | Shared | `gamemode/modules/property/sh_property.lua` |
| `Property:IsGroupMember(ply, entity)` | Shared | `gamemode/modules/property/sh_property.lua` |
| `Property:IsOwned(entity)` | Shared | `gamemode/modules/property/sh_property.lua` |
| `Property:IsOwner(ply, entity)` | Shared | `gamemode/modules/property/sh_property.lua` |
| `Property:IsProperty(entity)` | Shared | `gamemode/modules/property/sh_property.lua` |
| `Property:IsUnownable(entity)` | Shared | `gamemode/modules/property/sh_property.lua` |
| `Property:Knock(entity)` | Server | `gamemode/modules/property/sv_property.lua` |
| `Property:LoadSettings()` | Server | `gamemode/modules/property/sv_persistence.lua` |
| `Property:LookedAt(ply)` | Server | `gamemode/modules/property/sv_property.lua` |
| `Property:Open(entity)` | Server | `gamemode/modules/property/sv_property.lua` |
| `Property:OwnedBy(ply)` | Server | `gamemode/modules/property/sv_property.lua` |
| `Property:Publish(entity)` | Server | `gamemode/modules/property/sv_property.lua` |
| `Property:Record(entity)` | Server | `gamemode/modules/property/sv_property.lua` |
| `Property:RegisterClass(class)` | Shared | `gamemode/modules/property/sh_property.lua` |
| `Property:RegisterGroup(id, definition)` | Shared | `gamemode/modules/property/sh_property.lua` |
| `Property:Release(entity)` | Server | `gamemode/modules/property/sv_property.lua` |
| `Property:ReleaseAll(ply)` | Server | `gamemode/modules/property/sv_property.lua` |
| `Property:RemoveCoOwner(owner, entity, target)` | Server | `gamemode/modules/property/sv_property.lua` |
| `Property:RequestBuy(ply, entity)` | Server | `gamemode/modules/property/sv_property.lua` |
| `Property:RequestLock(ply, entity, lock)` | Server | `gamemode/modules/property/sv_property.lua` |
| `Property:RequestSell(ply, entity)` | Server | `gamemode/modules/property/sv_property.lua` |
| `Property:RequestShare(ply, entity, name, share)` | Server | `gamemode/modules/property/sv_property.lua` |
| `Property:RequestTitle(ply, entity, text)` | Server | `gamemode/modules/property/sv_property.lua` |
| `Property:SaveSettings(entity)` | Server | `gamemode/modules/property/sv_persistence.lua` |
| `Property:Sell(ply, entity)` | Server | `gamemode/modules/property/sv_property.lua` |
| `Property:SellAll(ply)` | Server | `gamemode/modules/property/sv_property.lua` |
| `Property:SetFixedTitle(entity, title)` | Server | `gamemode/modules/property/sv_persistence.lua` |
| `Property:SetGroup(entity, groupId, actor)` | Server | `gamemode/modules/property/sv_persistence.lua` |
| `Property:SetLocked(entity, locked, actor)` | Server | `gamemode/modules/property/sv_property.lua` |
| `Property:SetPriceOverride(entity, price, actor)` | Server | `gamemode/modules/property/sv_persistence.lua` |
| `Property:SetTitle(ply, entity, text)` | Server | `gamemode/modules/property/sv_property.lua` |
| `Property:SetUnownable(entity, unownable, actor)` | Server | `gamemode/modules/property/sv_persistence.lua` |
| `Property:Sync(ply)` | Server | `gamemode/modules/property/sv_property.lua` |
| `Property:TaxPlayer(ply)` | Server | `gamemode/modules/property/sv_tax.lua` |
| `Property:UseKeys(ply, lock)` | Server | `gamemode/modules/property/sv_property.lua` |
| `Property:ValueOf(owned)` | Server | `gamemode/modules/property/sv_tax.lua` |

## DarkRP.Rules

| Function | Realm | Defined in |
| --- | --- | --- |
| `Rules:ApplyAllSpeeds()` | Server | `gamemode/modules/rules/sv_movement.lua` |
| `Rules:ApplySpeeds(ply)` | Server | `gamemode/modules/rules/sv_movement.lua` |
| `Rules:CanDropWeapon(ply, weapon)` | Server | `gamemode/modules/rules/sv_weapons.lua` |
| `Rules:CanNoclip(ply)` | Server | `gamemode/modules/rules/sv_sandbox.lua` |
| `Rules:CanRespawn(ply)` | Server | `gamemode/modules/rules/sv_respawn.lua` |
| `Rules:Deny(ply, problem, ...)` | Server | `gamemode/modules/rules/sv_sandbox.lua` |
| `Rules:DropWeapon(ply, weapon)` | Server | `gamemode/modules/rules/sv_weapons.lua` |
| `Rules:IsLoadoutWeapon(ply, class)` | Server | `gamemode/modules/rules/sv_weapons.lua` |
| `Rules:IsProtected(ply)` | Server | `gamemode/modules/rules/sv_protection.lua` |
| `Rules:IsUndroppable(class)` | Server | `gamemode/modules/rules/sv_weapons.lua` |
| `Rules:Protect(ply, duration)` | Server | `gamemode/modules/rules/sv_protection.lua` |
| `Rules:SpeedsFor(ply)` | Server | `gamemode/modules/rules/sv_movement.lua` |
| `Rules:Unprotect(ply)` | Server | `gamemode/modules/rules/sv_protection.lua` |

## DarkRP.Trading

| Function | Realm | Defined in |
| --- | --- | --- |
| `Trading:Answer(requester, accept)` | Client | `gamemode/modules/trading/cl_trading.lua` |
| `Trading:CanTrade(a, b)` | Server | `gamemode/modules/trading/sv_trading.lua` |
| `Trading:Cancel(session, phrase, ...)` | Server | `gamemode/modules/trading/sv_trading.lua` |
| `Trading:ClearRequests(ply)` | Server | `gamemode/modules/trading/sv_trading.lua` |
| `Trading:Confirm(ply)` | Server | `gamemode/modules/trading/sv_trading.lua` |
| `Trading:Execute(session)` | Server | `gamemode/modules/trading/sv_trading.lua` |
| `Trading:Fail(session, problem, detail)` | Server | `gamemode/modules/trading/sv_trading.lua` |
| `Trading:Finish(session, completed)` | Server | `gamemode/modules/trading/sv_trading.lua` |
| `Trading:GetSession(ply)` | Server | `gamemode/modules/trading/sv_trading.lua` |
| `Trading:GetState()` | Client | `gamemode/modules/trading/cl_trading.lua` |
| `Trading:InRange(a, b)` | Server | `gamemode/modules/trading/sv_trading.lua` |
| `Trading:Inspect(session, now)` | Server | `gamemode/modules/trading/sv_trading.lua` |
| `Trading:IsOffered(slot)` | Client | `gamemode/modules/trading/cl_trading.lua` |
| `Trading:Leave(ply, phrase, ...)` | Server | `gamemode/modules/trading/sv_trading.lua` |
| `Trading:Monitor()` | Server | `gamemode/modules/trading/sv_trading.lua` |
| `Trading:MoveMoney(session)` | Server | `gamemode/modules/trading/sv_trading.lua` |
| `Trading:OfferLines(ply, offer)` | Server | `gamemode/modules/trading/sv_trading.lua` |
| `Trading:OnItemTouched(inventory, item)` | Server | `gamemode/modules/trading/sv_trading.lua` |
| `Trading:PartnerOf(session, ply)` | Server | `gamemode/modules/trading/sv_trading.lua` |
| `Trading:RemoveLine(offer, itemId)` | Server | `gamemode/modules/trading/sv_trading.lua` |
| `Trading:Request(a, b)` | Server | `gamemode/modules/trading/sv_trading.lua` |
| `Trading:RequestCancel()` | Client | `gamemode/modules/trading/cl_trading.lua` |
| `Trading:RequestConfirm()` | Client | `gamemode/modules/trading/cl_trading.lua` |
| `Trading:RequestItem(slot, amount)` | Client | `gamemode/modules/trading/cl_trading.lua` |
| `Trading:RequestMoney(amount)` | Client | `gamemode/modules/trading/cl_trading.lua` |
| `Trading:RequestReady(ready)` | Client | `gamemode/modules/trading/cl_trading.lua` |
| `Trading:ResetFlags(session)` | Server | `gamemode/modules/trading/sv_trading.lua` |
| `Trading:Resolve(session, ply, receiver)` | Server | `gamemode/modules/trading/sv_trading.lua` |
| `Trading:Respond(ply, requester, accept)` | Server | `gamemode/modules/trading/sv_trading.lua` |
| `Trading:SetItem(ply, slot, amount)` | Server | `gamemode/modules/trading/sv_trading.lua` |
| `Trading:SetMoney(ply, amount)` | Server | `gamemode/modules/trading/sv_trading.lua` |
| `Trading:SetReady(ply, ready)` | Server | `gamemode/modules/trading/sv_trading.lua` |
| `Trading:Start(a, b)` | Server | `gamemode/modules/trading/sv_trading.lua` |
| `Trading:StateOf(ply, offer)` | Server | `gamemode/modules/trading/sv_trading.lua` |
| `Trading:Sync(session)` | Server | `gamemode/modules/trading/sv_trading.lua` |
| `Trading:Validate(session)` | Server | `gamemode/modules/trading/sv_trading.lua` |

## DarkRP.UI

| Function | Realm | Defined in |
| --- | --- | --- |
| `UI:ActionRow(parent, label, icon, onClick, subtitle)` | Client | `gamemode/modules/interface/controls/cl_listrow.lua` |
| `UI:Approach(current, target, speed)` | Client | `gamemode/modules/interface/cl_draw.lua` |
| `UI:Avatar(parent, ply, size)` | Client | `gamemode/modules/interface/controls/cl_panel.lua` |
| `UI:Badge(text, x, y, color, filled)` | Client | `gamemode/modules/interface/cl_draw.lua` |
| `UI:BadgeSize(text)` | Client | `gamemode/modules/interface/cl_draw.lua` |
| `UI:Bar(x, y, width, height, fraction, color, background)` | Client | `gamemode/modules/interface/cl_draw.lua` |
| `UI:Binder(parent, value, onChange)` | Client | `gamemode/modules/interface/controls/cl_binder.lua` |
| `UI:Blend(target, fraction, from, to)` | Client | `gamemode/modules/interface/cl_draw.lua` |
| `UI:Blur(x, y, width, height, radius)` | Client | `gamemode/modules/interface/cl_draw.lua` |
| `UI:Box(x, y, width, height, color, radius)` | Client | `gamemode/modules/interface/cl_draw.lua` |
| `UI:BoxEx(x, y, width, height, color, topLeft, topRight, bottomLeft, bottomRight)` | Client | `gamemode/modules/interface/cl_draw.lua` |
| `UI:Button(parent, label, onClick, variant, icon)` | Client | `gamemode/modules/interface/controls/cl_button.lua` |
| `UI:Caption(text, x, y, color, alignX, alignY)` | Client | `gamemode/modules/interface/cl_draw.lua` |
| `UI:CaptionLabel(parent, text, color)` | Client | `gamemode/modules/interface/controls/cl_panel.lua` |
| `UI:Card(x, y, width, height, fill, border, radius)` | Client | `gamemode/modules/interface/cl_draw.lua` |
| `UI:Choose(options)` | Client | `gamemode/modules/interface/cl_dialogs.lua` |
| `UI:Circle(x, y, diameter, color)` | Client | `gamemode/modules/interface/cl_draw.lua` |
| `UI:Color(name)` | Client | `gamemode/modules/interface/cl_theme.lua` |
| `UI:Confirm(options)` | Client | `gamemode/modules/interface/cl_dialogs.lua` |
| `UI:ContextMenu()` | Client | `gamemode/modules/interface/cl_popup.lua` |
| `UI:ContrastText(color)` | Client | `gamemode/modules/interface/cl_draw.lua` |
| `UI:CreateFont(name, font)` | Client | `gamemode/modules/interface/cl_theme.lua` |
| `UI:Divider(parent)` | Client | `gamemode/modules/interface/controls/cl_panel.lua` |
| `UI:Dropdown(parent, placeholder, onSelect)` | Client | `gamemode/modules/interface/controls/cl_dropdown.lua` |
| `UI:Fade(x, y, width, height, color)` | Client | `gamemode/modules/interface/cl_draw.lua` |
| `UI:Field(parent, text, control)` | Client | `gamemode/modules/interface/controls/cl_panel.lua` |
| `UI:Font(name)` | Client | `gamemode/modules/interface/cl_theme.lua` |
| `UI:Frame(title, width, height, icon)` | Client | `gamemode/modules/interface/controls/cl_frame.lua` |
| `UI:Glow(x, y, width, height, color)` | Client | `gamemode/modules/interface/cl_draw.lua` |
| `UI:Hairline(x, y, length, vertical, color)` | Client | `gamemode/modules/interface/cl_draw.lua` |
| `UI:Icon(name, x, y, size, color, alignX, alignY)` | Client | `gamemode/modules/interface/cl_icons.lua` |
| `UI:IconButton(parent, icon, onClick, variant)` | Client | `gamemode/modules/interface/controls/cl_button.lua` |
| `UI:IconMaterial(name)` | Client | `gamemode/modules/interface/cl_icons.lua` |
| `UI:IsBlurEnabled()` | Client | `gamemode/modules/interface/cl_draw.lua` |
| `UI:IsTyping()` | Client | `gamemode/modules/interface/cl_input.lua` |
| `UI:Label(parent, text, font, color)` | Client | `gamemode/modules/interface/controls/cl_panel.lua` |
| `UI:ListRow(parent, label, icon, onClick)` | Client | `gamemode/modules/interface/controls/cl_listrow.lua` |
| `UI:Metric(name)` | Client | `gamemode/modules/interface/cl_theme.lua` |
| `UI:Nav(parent)` | Client | `gamemode/modules/interface/controls/cl_nav.lua` |
| `UI:OnBind(bind, id, callback)` | Client | `gamemode/modules/interface/cl_input.lua` |
| `UI:OnKey(id, resolve, callback)` | Client | `gamemode/modules/interface/cl_input.lua` |
| `UI:OpenShowcase()` | Client | `gamemode/modules/interface/showcase/cl_showcase.lua` |
| `UI:Outline(x, y, width, height, color, radius, thickness)` | Client | `gamemode/modules/interface/cl_draw.lua` |
| `UI:PaintTooltip(x, y, title, lines)` | Client | `gamemode/modules/interface/cl_tooltip.lua` |
| `UI:Panel(parent, fill)` | Client | `gamemode/modules/interface/controls/cl_panel.lua` |
| `UI:Prompt(options)` | Client | `gamemode/modules/interface/cl_dialogs.lua` |
| `UI:RebuildFonts()` | Client | `gamemode/modules/interface/cl_theme.lua` |
| `UI:Rect(x, y, width, height, color)` | Client | `gamemode/modules/interface/cl_draw.lua` |
| `UI:RefreshTooltip(panel)` | Client | `gamemode/modules/interface/cl_tooltip.lua` |
| `UI:RegisterFont(name, font)` | Client | `gamemode/modules/interface/cl_theme.lua` |
| `UI:RegisterIcon(name, path)` | Client | `gamemode/modules/interface/cl_icons.lua` |
| `UI:RemoveBind(bind, id)` | Client | `gamemode/modules/interface/cl_input.lua` |
| `UI:RemoveKey(id)` | Client | `gamemode/modules/interface/cl_input.lua` |
| `UI:Ring(x, y, diameter, color, thickness)` | Client | `gamemode/modules/interface/cl_draw.lua` |
| `UI:Row(parent, height, fill)` | Client | `gamemode/modules/interface/controls/cl_panel.lua` |
| `UI:Scale(value)` | Client | `gamemode/modules/interface/cl_theme.lua` |
| `UI:ScreenSize()` | Client | `gamemode/modules/interface/cl_theme.lua` |
| `UI:Scroll(parent)` | Client | `gamemode/modules/interface/controls/cl_panel.lua` |
| `UI:Section(parent, title, icon)` | Client | `gamemode/modules/interface/controls/cl_panel.lua` |
| `UI:SetAccent(color)` | Client | `gamemode/modules/interface/cl_theme.lua` |
| `UI:SetBlur(enabled)` | Client | `gamemode/modules/interface/cl_draw.lua` |
| `UI:Shadow(x, y, width, height, radius, spread, color)` | Client | `gamemode/modules/interface/cl_draw.lua` |
| `UI:ShadowText(text, font, x, y, color, alignX, alignY)` | Client | `gamemode/modules/interface/cl_draw.lua` |
| `UI:Slider(parent, minimum, maximum, value, decimals)` | Client | `gamemode/modules/interface/controls/cl_slider.lua` |
| `UI:Surface(x, y, width, height, color, radius, blur)` | Client | `gamemode/modules/interface/cl_draw.lua` |
| `UI:Tabs(parent)` | Client | `gamemode/modules/interface/controls/cl_tabs.lua` |
| `UI:Text(text, font, x, y, color, alignX, alignY)` | Client | `gamemode/modules/interface/cl_draw.lua` |
| `UI:TextEntry(parent, placeholder, icon)` | Client | `gamemode/modules/interface/controls/cl_textentry.lua` |
| `UI:TextSize(text, font)` | Client | `gamemode/modules/interface/cl_draw.lua` |
| `UI:Tint(target, source, alpha)` | Client | `gamemode/modules/interface/cl_draw.lua` |
| `UI:Toggle(parent, checked, onChange)` | Client | `gamemode/modules/interface/controls/cl_toggle.lua` |
| `UI:ToggleCursor()` | Client | `gamemode/modules/interface/cl_input.lua` |
| `UI:Tooltip(panel, title, text)` | Client | `gamemode/modules/interface/cl_tooltip.lua` |
| `UI:Truncate(text, font, maxWidth)` | Client | `gamemode/modules/interface/cl_draw.lua` |
| `UI:Wrap(text, font, maxWidth)` | Client | `gamemode/modules/interface/cl_draw.lua` |
| `UI:WrapTooltip(text)` | Client | `gamemode/modules/interface/cl_tooltip.lua` |

## DarkRP.UI.Menu

| Function | Realm | Defined in |
| --- | --- | --- |
| `Menu:BuildNavigation(tabs)` | Client | `gamemode/modules/interface/cl_menu.lua` |
| `Menu:BuildShell()` | Client | `gamemode/modules/interface/cl_menu.lua` |
| `Menu:Close()` | Client | `gamemode/modules/interface/cl_menu.lua` |
| `Menu:IsOpen()` | Client | `gamemode/modules/interface/cl_menu.lua` |
| `Menu:Open(id)` | Client | `gamemode/modules/interface/cl_menu.lua` |
| `Menu:Rebuild()` | Client | `gamemode/modules/interface/cl_menu.lua` |
| `Menu:Refresh()` | Client | `gamemode/modules/interface/cl_menu.lua` |
| `Menu:RegisterTab(id, definition)` | Client | `gamemode/modules/interface/cl_menu.lua` |
| `Menu:RemoveTab(id)` | Client | `gamemode/modules/interface/cl_menu.lua` |
| `Menu:Select(id)` | Client | `gamemode/modules/interface/cl_menu.lua` |
| `Menu:Show(id)` | Client | `gamemode/modules/interface/cl_menu.lua` |
| `Menu:Toggle()` | Client | `gamemode/modules/interface/cl_menu.lua` |
| `Menu:VisibleTabs()` | Client | `gamemode/modules/interface/cl_menu.lua` |

## DarkRP.Voice

| Function | Realm | Defined in |
| --- | --- | --- |
| `Voice:ApplyScale(talker, scale)` | Client | `gamemode/modules/voice/cl_voice.lua` |
| `Voice:CanTalk(ply)` | Server | `gamemode/modules/voice/sv_voice.lua` |
| `Voice:CycleMode(ply)` | Server | `gamemode/modules/voice/sv_voice.lua` |
| `Voice.Falloff(distance, range)` | Client | `gamemode/modules/voice/cl_voice.lua` |
| `Voice:FindMode(id)` | Shared | `gamemode/modules/voice/sh_voice.lua` |
| `Voice:Forget(ply)` | Server | `gamemode/modules/voice/sv_voice.lua` |
| `Voice:GetMode(ply)` | Shared | `gamemode/modules/voice/sh_voice.lua` |
| `Voice:GetModeIndex(ply)` | Shared | `gamemode/modules/voice/sh_voice.lua` |
| `Voice:GetRange(ply)` | Shared | `gamemode/modules/voice/sh_voice.lua` |
| `Voice:Hears(listener, talker)` | Server | `gamemode/modules/voice/sv_voice.lua` |
| `Voice:IsOnRadio(ply)` | Shared | `gamemode/modules/voice/sh_voice.lua` |
| `Voice:IsSpeaking(ply)` | Client | `gamemode/modules/voice/cl_voice.lua` |
| `Voice:MembershipOf(snapshot, ply)` | Server | `gamemode/modules/voice/sv_voice.lua` |
| `Voice:OnSharedRadio(snapshot, listener, talker)` | Server | `gamemode/modules/voice/sv_voice.lua` |
| `Voice:RadioChannelsOf(ply)` | Shared | `gamemode/modules/voice/sh_voice.lua` |
| `Voice:RefreshAll()` | Server | `gamemode/modules/voice/sv_voice.lua` |
| `Voice:RefreshListener(listener, snapshot)` | Server | `gamemode/modules/voice/sv_voice.lua` |
| `Voice:RefreshPlayer(ply)` | Server | `gamemode/modules/voice/sv_voice.lua` |
| `Voice:RefreshTalker(talker, snapshot)` | Server | `gamemode/modules/voice/sv_voice.lua` |
| `Voice:RequestRadio(enabled)` | Client | `gamemode/modules/voice/cl_voice.lua` |
| `Voice:ScaleFor(listener, talker)` | Client | `gamemode/modules/voice/cl_voice.lua` |
| `Voice:SetMode(ply, mode)` | Server | `gamemode/modules/voice/sv_voice.lua` |
| `Voice:SetRadio(ply, enabled)` | Server | `gamemode/modules/voice/sv_voice.lua` |
| `Voice:SharesRadio(first, second)` | Shared | `gamemode/modules/voice/sh_voice.lua` |
| `Voice:Snapshot()` | Server | `gamemode/modules/voice/sv_voice.lua` |
| `Voice:SnapshotTalker(snapshot, ply)` | Server | `gamemode/modules/voice/sv_voice.lua` |
| `Voice:Tick()` | Server | `gamemode/modules/voice/sv_voice.lua` |
| `Voice:UpdateVolumes()` | Client | `gamemode/modules/voice/cl_voice.lua` |
| `Voice:Verdict(snapshot, listener, talker)` | Server | `gamemode/modules/voice/sv_voice.lua` |

## DarkRP.Votes

| Function | Realm | Defined in |
| --- | --- | --- |
| `Votes:AnswerNext(answer)` | Client | `gamemode/modules/voting/cl_voting.lua` |
| `Votes:Busiest(voters)` | Server | `gamemode/modules/voting/sv_voting.lua` |
| `Votes:CanStartPoll(ply, text)` | Server | `gamemode/modules/voting/sv_polls.lua` |
| `Votes:Cancel(target)` | Server | `gamemode/modules/voting/sv_voting.lua` |
| `Votes:CancelAll()` | Server | `gamemode/modules/voting/sv_polls.lua` |
| `Votes:Cast(handle, answer)` | Client, Server | `gamemode/modules/voting/cl_voting.lua` |
| `Votes:CountFor(ply)` | Server | `gamemode/modules/voting/sv_voting.lua` |
| `Votes:CountOpen()` | Server | `gamemode/modules/voting/sv_voting.lua` |
| `Votes:Expire()` | Client | `gamemode/modules/voting/cl_voting.lua` |
| `Votes:Finish(vote, cancelled)` | Server | `gamemode/modules/voting/sv_voting.lua` |
| `Votes:Forget(ply)` | Server | `gamemode/modules/voting/sv_voting.lua` |
| `Votes:Get(id)` | Server | `gamemode/modules/voting/sv_voting.lua` |
| `Votes:GetActive()` | Client, Server | `gamemode/modules/voting/cl_voting.lua` |
| `Votes:IsRunning(id)` | Server | `gamemode/modules/voting/sv_voting.lua` |
| `Votes:NextHandle()` | Server | `gamemode/modules/voting/sv_voting.lua` |
| `Votes:Outcome(vote)` | Server | `gamemode/modules/voting/sv_voting.lua` |
| `Votes:OwnPollWait(ply)` | Server | `gamemode/modules/voting/sv_polls.lua` |
| `Votes:PollWait()` | Server | `gamemode/modules/voting/sv_polls.lua` |
| `Votes:RemoveVoter(vote, ply)` | Server | `gamemode/modules/voting/sv_voting.lua` |
| `Votes:Start(options)` | Server | `gamemode/modules/voting/sv_voting.lua` |
| `Votes:StartPoll(ply, question)` | Server | `gamemode/modules/voting/sv_polls.lua` |

## DarkRP.World

| Function | Realm | Defined in |
| --- | --- | --- |
| `World:Create(class, position, angles)` | Server | `gamemode/modules/world/sv_world.lua` |
| `World:Forget(entity)` | Server | `gamemode/modules/world/sv_world.lua` |
| `World:IsPersistent(entity)` | Server | `gamemode/modules/world/sv_world.lua` |
| `World:Load()` | Server | `gamemode/modules/world/sv_world.lua` |
| `World:Persist(entity)` | Server | `gamemode/modules/world/sv_world.lua` |
| `World:Place(ply, class)` | Server | `gamemode/modules/world/sv_world.lua` |
| `World:RegisterPlaceable(class, definition)` | Server | `gamemode/modules/world/sv_world.lua` |
| `World:Restore(row)` | Server | `gamemode/modules/world/sv_world.lua` |
| `World:Save(entity)` | Server | `gamemode/modules/world/sv_world.lua` |
