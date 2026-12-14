# pocket-base (`B4XDaisyPocketBase`)

DaisyUI `PocketBase` component for B4X (B4A Android).

## 1. Overview
- **Class**: `B4XDaisyPocketBase`
- **Lifecycle Type**: `UNVERIFIED (no demo found)`
- **Library Source** *(read-only reference — never add to user project)*: [`B4XDaisyPocketBase.bas`](https://github.com/Mashiane/Sithaso-B4XDaisy-UIKit---Native-Android-Components-inspired-by-DaisyUI/blob/main/B4XDaisyUIKit/B4XDaisyPocketBase.bas)
- **Demo Reference**: (none found — Documented-only; API extracted from library source)
- **Web DaisyUI Mapping**: `.pocket-base` → `B4XDaisyPocketBase`

## 2. Verified B4X Syntax & Recipe
```b4x
Dim pb As B4XDaisyPocketBase
pb.Initialize(Me, "pb", "https://my-pocketbase.app", "posts")

' Populate record fields and create a record asynchronously.
pb.SetField("title", "Work order #104")
Wait For (pb.CREATE) Complete (res As Map)
If pb.Success Then Log("Created record ID: " & pb.PrimaryKey)

' Read schema key list or decode an issued JWT.
Wait For (pb.ListKeys) Complete (keys As List)
Dim claims As Map = pb.GetJWTPayload("jwt-token")
```

## 3. Native Composition Rules & Gotchas
### Lifecycle Sequence
1. Component `B4XDaisyPocketBase` is declared in library source but no demo page references or instantiates it.

### Preconditions & Gotchas
- Not demonstrated in any demo page.
- Verify source code and internal dependencies directly before production use.
- Configure the collection schema before calling `ListKeys`.
- `CREATE`, `READ`, `UPDATE`, `DELETE`, `SELECT_ALL`, `SetField`, `SetRecord`, and `Success` are extracted from unqualified B4X-public `Sub`s and `Class_Globals` `Public` fields in `B4XDaisyPocketBase.bas`.

### Discrepancies & API Nuances
- Component `B4XDaisyPocketBase` exists in B4A source but has no corresponding demo usage in B4XPage*.bas / B4XMainPage.bas.

## 4. Designer Properties
(none declared in packaged source)

## 5. Declared Events
- `Connect (data As Map)`
- `Disconnect (data As Map)`
- `ConnectError (data As Map)`
- `RealTime (data As Map)`
- `Changes (e As Map)`
- `Change (Action As String, Record As Map, TableName As String)`
- `AuthChange (Token As String, Model As Map)`
- `BeforeSend (url As object, options As Object)`
- `AfterSend (response As Object, data As Object)`

## 6. Public Methods & APIs
- `Initialize(Module As Object, EventName As String, Url As String, Table As String) As B4XDaisyPocketBase`
- `AddFilter(Fltr As String)`
- `ClearHeaders`
- `setApiKey(Value As String)`
- `CancelAllRequests`
- `SetAutoCancellation(Value As Boolean)`
- `CancelRequest(ReqKey As String)`
- `setNoCache(Value As Boolean)`
- `getNoCache As Boolean`
- `SchemaAddLongText1(B As String) As B4XDaisyPocketBase`
- `SchemaAddLongText(lstBools As List) As B4XDaisyPocketBase`
- `PutRecursive(Data As Map, Path As String, Value As Object)`
- `GetRecursive(Data As Map, Path As String) As Object`
- `RealtimePublish(Module As Object, TopicName As String, Value As String)`
- `DELETE_ALL_REST(Table As String) As ResumableSub`
- `DELETE_ALL_RESTAUTH(Table As String) As ResumableSub`
- `SERVER_DATE_TIME As ResumableSub`
- `SEND_EMAIL_REST(ToEmail As String, Subject As String, Message As String) As ResumableSub`
- `SetSchemaFromDataModel1(SourceTable As String, Models As Map)`
- `SetSchemaFromDataModel(Models As Map)`
- `SetFieldsFromDataModel(Models As Map)`
- `RemoveFields(lstThemFields As List)`
- `BuildFileURL(Id As String, FileName As String) As String`
- `BuildFileThumbNailURL(Id As String, FileName As String, Width As String, Height As String) As String`
- `getFileURL(Rec As Map, FilesFieldName As String) As String`
- `GetURLLink(FilesFieldName As String) As String`
- `GetRecordURLLink(Rec As Map, Table As String, FilesFieldName As String) As String`
- `setTableName(Value As String)`
- `SchemaAddIndex(IdxName As String, Unique As Boolean) As B4XDaisyPocketBase`
- `SchemaAddIndexes(lstIdxNames1 As List) As B4XDaisyPocketBase`
- `SchemaAddUniqueIndexes(lstIdxNames1 As List) As B4XDaisyPocketBase`
- `SchemaAddBlob(lstBools As List) As B4XDaisyPocketBase`
- `SchemaAddFile(lstBools As List) As B4XDaisyPocketBase`
- `SchemaAddFile1(B As String) As B4XDaisyPocketBase`
- `SchemaAddBlob1(B As String) As B4XDaisyPocketBase`
- `SchemaAddBoolean(lstBools As List) As B4XDaisyPocketBase`
- `SchemaAddBoolean1(B As String) As B4XDaisyPocketBase`
- `SchemaAddDouble1(B As String) As B4XDaisyPocketBase`
- `SchemaAddDouble(lstBools As List) As B4XDaisyPocketBase`
- `SchemaAddFloat1(B As String) As B4XDaisyPocketBase`
- `SchemaAddFloat(lstBools As List) As B4XDaisyPocketBase`
- `SchemaAddText1(B As String) As B4XDaisyPocketBase`
- `SchemaAddText(lstBools As List) As B4XDaisyPocketBase`
- `SchemaAddInt1(B As String) As B4XDaisyPocketBase`
- `SchemaAddInt(lstBools As List) As B4XDaisyPocketBase`
- `SchemaAddNumber(lstBools As List) As B4XDaisyPocketBase`
- `SchemaAddNumber1(B As String) As B4XDaisyPocketBase`
- `SchemaAddRelation(lstBools As List) As B4XDaisyPocketBase`
- `SchemaAddRelation1(B As String) As B4XDaisyPocketBase`
- `SchemaAddJson(lstBools As List) As B4XDaisyPocketBase`
- `SchemaAddJson1(B As String) As B4XDaisyPocketBase`
- `AddHeader(Prop As String, Value As String)`
- `SELECT_RAW(Qry As String) As ResumableSub`
- `SELECT_ALL As ResumableSub`
- `SELECT_ALL_FETCH As ResumableSub`
- `CREATE As ResumableSub`
- `UPDATE As ResumableSub`
- `DELETE_FETCH(DelID As String) As ResumableSub`
- `findWhereOrderByFetch(WhereMap As Map, lstWhereOps As List, lstOrderByx As List) As ResumableSub`
- `SELECT_ALL_USERS As ResumableSub`
- `SELECT_ALL_ADMINS As ResumableSub`
- `GetDataModel As ResumableSub`
- `GetDataModelOfTable(TblName As String) As ResumableSub`
- `GetDataModels(E As String, P As String) As ResumableSub`
- `GetViews(E As String, P As String) As ResumableSub`
- `SELECT_ALL_COLLECTIONS_NAMES(E As String, P As String) As ResumableSub`
- `SELECT_COLLECTIONS As ResumableSub`
- `SELECT_ALL_COLLECTIONS(E As String, P As String) As ResumableSub`
- `Subscribe(Module As Object, Table As String)`
- `RealtimeSubscribe(TopicName As String, Module As Object, MethodName As String)`
- `RealtimeUnSubscribe(TopicName As String)`
- `RealtimeUnSubscribeByPrefix(TopicName As String)`
- `SubscribeToRecord(Module As Object, Table As String, Id As String)`
- `UnSubscribe(Table As String)`
- `UnSubscribeToRecord(Table As String, Id As String)`
- `CREATE_OR_UPDATE As ResumableSub`
- `GetAffectedID As B4XDaisyPocketBase`
- `CREATE_OR_UPDATE_BY_FIELD(FldName As String) As ResumableSub`
- `CREATE_FORM As ResumableSub`
- `CREATE_FORMDATA(FileField As String) As ResumableSub`
- `EstablishFileUrl(FileField As String, UrlField As String)`
- `SELECT_VIEW(ViewName As String) As ResumableSub`
- `GetRecordsCount As Int`
- `EstablishFileUrl1(Rec As Map, FileField As String, UrlField As String)`
- `GetDocumentURL(FileField As String) As String`
- `getFileURLTo(Rec As Map, FileField As String, UrlField As String)`
- `GET_ID_BY_FIELD(FldName As String, FldValue As String) As ResumableSub`
- `GET_ID_BY_FIELD_FETCH(FldName As String, FldValue As String) As ResumableSub`
- `READ_ID_BY_FETCH(FldName As String, FldValue As String) As ResumableSub`
- `UPDATE_BY_STRING(FldName As String, FldValue As String) As ResumableSub`
- `UPDATE_BY(FldName As String, FldValue As String) As ResumableSub`
- `UPDATE_PER_FIELD As ResumableSub`
- `READ(Id As String) As ResumableSub`
- `READ_FIELDS(Id As String, lstFields As List) As ResumableSub`
- `READ_USER(Id As String) As ResumableSub`
- `READ_ADMIN(Id As String) As ResumableSub`
- `READ_COLLECTION(Id As String) As ResumableSub`
- `READ_BY_STRING(FldName As String, FldValue As String) As ResumableSub`
- `READ_ID_WHERE(WhereIs As Map) As ResumableSub`
- `READ_BY_STRING_FETCH(FldName As String, FldValue As Object) As ResumableSub`
- `READ_BY_STRING_FIELDS(FldName As String, FldValue As String, lstFields As List) As ResumableSub`
- `READ_BY_STRING_FIELDS_FETCH(FldName As String, FldValue As Object, lstTheseFlds As List) As ResumableSub`
- `READ_FETCH(Id As String) As ResumableSub`
- `READ_FIELDS_FETCH(FldValue As Object, lstTheseFlds As List) As ResumableSub`
- `READ_BY_STRING_FIELDS1(FldName As String, FldValue As Object) As ResumableSub`
- `READ_ID_BY(FldName As String, FldValue As Object) As ResumableSub`
- `READ_ID_BY_STRING(FldName As String, FldValue As String) As ResumableSub`
- `READ_ID_BY_STRING_FETCH(FldName As String, FldValue As String) As ResumableSub`
- `READ_BY(FldName As String, FldValue As Object) As ResumableSub`
- `READ_BY_FETCH(FldName As String, FldValue As Object) As ResumableSub`
- `READ_BY_FIELDS(FldName As String, FldValue As Object, lstFields As List) As ResumableSub`
- `READ_BY_FIELDS_FETCH(FldName As String, FldValue As Object, lstTheseFlds As List) As ResumableSub`
- `ContainsKey(Id As String) As ResumableSub`
- `ContainsKeyFetch(Id As String) As ResumableSub`
- `ContainsField(FldName As String, FldValue As Object) As ResumableSub`
- `ContainsFieldFetch(FldName As String, Id As String) As ResumableSub`
- `ListKeys As ResumableSub`
- `DELETE_ALL As ResumableSub`
- `GetKeyValues(HasNothing As Boolean, K As String, V As String) As ResumableSub`
- `GetKeyValuesFromList(lstSource As List, HasNothing As Boolean, K As String, V As String) As Map`
- `DELETE(Id As String) As ResumableSub`
- `DELETE_MULTIPLE(lstItems As List) As ResumableSub`
- `SetField(FldName As String, FldValue As Object) As B4XDaisyPocketBase`
- `RecordFromMap(Sm As Map)`
- `FirstRecord As Map`
- `CLEAR_WHERE As B4XDaisyPocketBase`
- `ADD_GROUP_BY(lstGrpBys As List)`
- `Reset As B4XDaisyPocketBase`
- `ADD_FIELD(Fld As String) As B4XDaisyPocketBase`
- `getFields As List`
- `setFields(lstTflds As List)`
- `FILE_FIELD(Fld As String, FldUrl As String) As B4XDaisyPocketBase`
- `ADD_FILE_FIELD(Fld As String, FldURL As String) As B4XDaisyPocketBase`
- `ADD_FIELDS(lstFields As List) As B4XDaisyPocketBase`
- `ADD_EXPAND(Sexpand As String) As B4XDaisyPocketBase`
- `ADD_WHERE(Fld As String, Operator As String, Value As Object) As B4XDaisyPocketBase`
- `ADD_WHERE_STRING(Fld As String, Operator As String, Value As Object) As B4XDaisyPocketBase`
- `ADD_OR_WHERE_STRING(Fld As String, Operator As String, Value As Object) As B4XDaisyPocketBase`
- `ADD_OR_WHERE(Fld As String, Operator As String, Value As Object) As B4XDaisyPocketBase`
- `WHERE_OR(Pos As Int) As B4XDaisyPocketBase`
- `WHERE_AND(Pos As Int) As B4XDaisyPocketBase`
- `ADD_ORDER_BY(Fld As String) As B4XDaisyPocketBase`
- `ADD_ORDER_BY_DESC(Fld As String) As B4XDaisyPocketBase`
- `NextRow As Boolean`
- `SetRecord(Rec As Map)`
- `PrepareRecord`
- `PrepareForm`
- `SetFormFile(FldName As String, FldValue As Object) As B4XDaisyPocketBase`
- `SetForm(Map As Map)`
- `SetFormField(FldName As String, FldValue As Object) As B4XDaisyPocketBase`
- `setPosition(Pos As Int)`
- `SetRecordAt(Pos As Int, Rec As Map)`
- `getPosition As Int`
- `GetInt(Fld As String) As Int`
- `GetLong(Fld As String) As Long`
- `GetString(Fld As String) As String`
- `GetImage(Fld As String) As String`
- `GetBoolean(Fld As String) As Boolean`
- `GetDouble(Fld As String) As Double`
- `GetRecord(Pos As Int) As Map`
- `MoveFirst`
- `MoveLast`
- `MovePrevious`
- `MoveNext`
- `findWhereOrderBy(WhereMap As Map, lstWhereOps As List, lstOrderByx As List) As ResumableSub`
- `findWhere(WhereMap As Map, lstWhereOps As List) As ResumableSub`
- `findWhereFetch(WhereMap As Map, lstWhereOps As List) As ResumableSub`
- `DELETE_BY(FldName As String, FldValue As String) As ResumableSub`
- `DELETE_BY_STRING(FldName As String, FldValue As String) As ResumableSub`
- `deleteWhere(PriKey As String, WhereMap As Map, lstWhereOps As List) As ResumableSub`
- `DELETE_WHERE As ResumableSub`
- `ExistsByString(FldName As String, FldValue As Object) As ResumableSub`
- `ExistsByStringFetch(FldName As String, FldValue As Object) As ResumableSub`
- `Exists(FldName As String, FldValue As Object) As ResumableSub`
- `ExistsFetch(FldName As String, FldValue As Object) As ResumableSub`
- `ExistsWhere(Where As Map) As ResumableSub`
- `ExistsWhereFetch(Where As Map) As ResumableSub`
- `COUNT_ALL As ResumableSub`
- `SELECT_WHERE As ResumableSub`
- `SELECT_WHERE_FETCH As ResumableSub`
- `GetFirstListItem(Table As String) As ResumableSub`
- `GetFirstListItemFetch(Table As String) As ResumableSub`
- `SELECT_WHERE1 As ResumableSub`
- `SELECT_WHERE1_FETCH As ResumableSub`
- `SetRecords(lstItems As List)`
- `NextID As String`
- `AssignRealRecord(DbRecord As Map)`
- `GetRealRecord(DbRecord As Map) As Map`
- `CREATE_USER(Profile As Map) As ResumableSub`
- `CREATE_USER_FORM As ResumableSub`
- `CHANGE_USER_PASSWORD(UEmail As String, NewPassword As String, ConfirmPassword As String) As ResumableSub`
- `CREATE_ADMIN(Profile As Map) As ResumableSub`
- `CREATE_COLLECTION(NameOf As String, ColType As String, lstColSchema As List) As ResumableSub`
- `Schema_CreateCollection(NameOf As String, ColType As String, Options As Map) As ResumableSub`
- `CREATE_COLLECTION1(NameOf As String, lstColSchema As List, ScreateRule As String, SupdateRule As String, SdeleteRule As String, SlistRule As String, SviewRule As String) As ResumableSub`
- `CREATE_COLLECTION2(NameOf As String, TypeOf As String, lstColSchema As List, ScreateRule As String, SupdateRule As String, SdeleteRule As String, SlistRule As String, SviewRule As String, lstIndexes As List, Options As Map) As ResumableSub`
- `CREATE_COLLECTION_ORIGINAL(Col As Map) As ResumableSub`
- `UPDATE_COLLECTION(ColName As String, ColSchema As Map) As ResumableSub`
- `UPDATE_COLLECTION_ORIGINAL(Col As Map) As ResumableSub`
- `UPDATE_COLLECTION1(NameOf As String, lstColSchema As List, ScreateRule As String, SupdateRule As String, SdeleteRule As String, SlistRule As String, SviewRule As String) As ResumableSub`
- `UPDATE_COLLECTION2(ColName As String, TypeOf As String, lstColSchema As List, ScreateRule As String, SupdateRule As String, SdeleteRule As String, SlistRule As String, SviewRule As String, lstIndexes As List, Options As Map) As ResumableSub`
- `UPDATE_USER(Id As String, Profile As Map) As ResumableSub`
- `UPDATE_ADMIN(Id As String, Profile As Map) As ResumableSub`
- `DELETE_USER(Id As String) As ResumableSub`
- `DELETE_ADMIN(Id As String) As ResumableSub`
- `DELETE_COLLECTION(ColName As String) As ResumableSub`
- `USER_REQUEST_VERIFICATION(Email As String) As ResumableSub`
- `USER_REQUEST_PASSWORD_RESET(Email As String) As ResumableSub`
- `USER_REQUEST_EMAIL_CHANGE(Email As String) As ResumableSub`
- `USER_CONFIRM_EMAIL_CHANGE(Token As String, Email As String) As ResumableSub`
- `USER_CONFIRM_VERIFICATION(Token As String) As ResumableSub`
- `USER_CONFIRM_PASSWORD_RESET(Token As String, NewPassword As String, ConfimPassword As String) As ResumableSub`
- `USER_AUTH_WITH_PASSWORD(Email As String, Pwd As String) As ResumableSub`
- `USER_AUTH_REFRESH As ResumableSub`
- `ADMIN_AUTH_WITH_PASSWORD(Email As String, Pwd As String) As ResumableSub`
- `ADMIN_REQUEST_PASSWORD_RESET(Email As String) As ResumableSub`
- `ADMIN_CONFIRM_PASSWORD_RESET(Token As String, NewPassword As String, ConfimPassword As String) As ResumableSub`
- `ADMIN_AUTH_REFRESH As ResumableSub`
- `BATCH_CREATE`
- `BATCH_SEND As ResumableSub`
- `BATCH_ADD_CREATE`
- `BATCH_ADD_UPSERT`
- `BATCH_ADD_UPDATE`
- `BATCH_ADD_DELETE`
- `USER_SIGNOUT`
- `USER_TOKEN As String`
- `USER_MODEL As String`
- `USER_ISVALID As Boolean`
- `SchemaToPocketBase As Map`
- `SchemaRestoreFromAsset(SassetFile As String, Semail As String, Spassword As String) As ResumableSub`
- `SchemaAddFromAsset(SassetFile As String, Semail As String, Spassword As String) As ResumableSub`
- `SchemaRestore(Surl As String, Semail As String, Spassword As String, lstCollections As List) As ResumableSub`
- `SchemaAdd(Surl As String, Semail As String, Spassword As String, lstCollections As List) As ResumableSub`
- `SchemaUpdate(Surl As String, Semail As String, Spassword As String, lstCollections As List) As ResumableSub`
- `SchemaBackUp(PrjName As String, Surl As String, Semail As String, Spassword As String) As ResumableSub`
- `Download(Content As String, FileName As String)`
- `SetRecordAsIs(Rec As Map)`
- `SchemaGet(PrjName As String, Surl As String, Semail As String, Spassword As String) As ResumableSub`
- `SchemaTableGet(FtblName As String, Surl As String, Semail As String, Spassword As String) As ResumableSub`
- `MoveStart`
- `SetNextID`
- `ADD_ORDER_BY_UPDATED_AT As B4XDaisyPocketBase`
- `ADD_ORDER_BY_CREATED_AT As B4XDaisyPocketBase`
- `USER_REVOKE_GOOGLE_TOKEN`
- `USER_AUTH_WITH_GOOGLE As ProfileType`
- `SchemaClear`
- `RemoveField(FldName As String)`
- `SELECT_TO_VIEW(NameOf As String) As ResumableSub`
- `SELECT_TO_VIEW_ONLY(NameOf As String) As ResumableSub`
- `orderBy(lstFldNames As List) As B4XDaisyPocketBase`
- `groupBy(lstFldNames As List) As B4XDaisyPocketBase`
- `orderByDesc(lstFldNames As List) As B4XDaisyPocketBase`
- `selectFields(lstFldNames As List) As B4XDaisyPocketBase`
- `whereEqual(FldName As String, FldValue As Object) As B4XDaisyPocketBase`
- `OrWhereEqual(FldName As String, FldValue As Object) As B4XDaisyPocketBase`
- `whereGreaterThan(FldName As String, FldValue As Object) As B4XDaisyPocketBase`
- `OrWhereGreaterThan(FldName As String, FldValue As Object) As B4XDaisyPocketBase`
- `whereGreaterThanEqualTo(FldName As String, FldValue As Object) As B4XDaisyPocketBase`
- `OrWhereGreaterThanEqualTo(FldName As String, FldValue As Object) As B4XDaisyPocketBase`
- `whereLike(FldName As String, FldValue As Object) As B4XDaisyPocketBase`
- `OrWhereLike(FldName As String, FldValue As Object) As B4XDaisyPocketBase`
- `whereNotLike(FldName As String, FldValue As Object) As B4XDaisyPocketBase`
- `OrWhereNotLike(FldName As String, FldValue As Object) As B4XDaisyPocketBase`
- `whereLessThanEqualTo(FldName As String, FldValue As Object) As B4XDaisyPocketBase`
- `OrWhereLessThanEqualTo(FldName As String, FldValue As Object) As B4XDaisyPocketBase`
- `whereLessThan(FldName As String, FldValue As Object) As B4XDaisyPocketBase`
- `OrWhereLessThan(FldName As String, FldValue As Object) As B4XDaisyPocketBase`
- `whereBetween(FldName As String, FldStart As Object, FldEnd As Object) As B4XDaisyPocketBase`
- `whereNotEqual(FldName As String, FldValue As Object) As B4XDaisyPocketBase`
- `OrWhereNotEqual(FldName As String, FldValue As Object) As B4XDaisyPocketBase`
- `SetAuthorizationBearerToken(Token As String)`
- `CREATE_VIEW(NameOf As String, Qry As String) As ResumableSub`
- `GetJWTPayload(Token As String) As Map`

## 7. Public Fields
- `DB_BOOL As String`
- `DB_INT As String`
- `DB_FILE As String`
- `DB_STRING As String`
- `DB_REAL As String`
- `DB_BLOB As String`
- `DB_FLOAT As String`
- `DB_INTEGER As String`
- `DB_TEXT As String`
- `DB_LONGTEXT As String`
- `DB_DOUBLE As String`
- `DB_NUMBER As String`
- `DB_RELATION As String`
- `DB_JSON As String`
- `DB_DATE As String`
- `UseAPIKey As Boolean`
- `RowCount As Int`
- `Record As Map`
- `result As List`
- `Success As Boolean`
- `Tag As Object`
- `Schema As Map`
- `PrimaryKey As String`
- `DisplayField As String`
- `Singular As String`
- `Plural As String`
- `DisplayValue As String`
- `UserProfile As ProfileType`
- `IsAuthenticated As Boolean`
- `ShowLog As Boolean`
- `Operations As List`
- `UseBatch As Boolean`
- `UseRawInsertForm As Boolean`
- `UseRawUpdateForm As Boolean`
- `UsersCollectionName As String`
- `skipTotal As Boolean`
- `batchSize As Int`
- `Upgrade As Boolean`
- `ListRule As String`
- `ViewRule As String`
- `CreateRule As String`
- `UpdateRule As String`
- `DeleteRule As String`
- `MatchSchema As Boolean`
- `CountRecords As Boolean`
- `UserRecord As Map`
- `UserToken As String`
- `UserModel As Map`
- `UserValid As Boolean`
- `GetFiles As Boolean`

