let
  BaseUrl = "https://acleddata.com/",

  // Parameters are defined in a local file that is git ignored
  pUsername = ParameterUsername,
  pPassword = ParameterPassword,
  pClientId = ParameterClientId,

  FormBody = Uri.BuildQueryString([
      username   = pUsername,
      password   = pPassword,
      grant_type = "password",
      client_id  = pClientId
  ]),
  TokResp = Web.Contents(
              BaseUrl,
              [
                RelativePath = "oauth/token",
                Headers = [ #"Content-Type" = "application/x-www-form-urlencoded" ],
                Content = Text.ToBinary(FormBody),
                Timeout = #duration(0,0,90,0),
                ManualStatusHandling = {400,401,403,404,409,415,429,500,502,503,504}
              ]),
  TokStatus = Value.Metadata(TokResp)[Response.Status]?,
  TokText   = try Text.FromBinary(TokResp, TextEncoding.Utf8) otherwise "",
  TokJsonTry = try Json.Document(TokResp),

  AccessTok =
      if TokStatus <> 200 or TokJsonTry[HasError] then
          error "Token call failed. Status=" & Text.From(TokStatus) &
                " Body=" & Text.Start(TokText, 400)
      else
          TokJsonTry[Value][access_token],

  DataResp = Web.Contents(
               BaseUrl,
               [
                 RelativePath = "api/acled/read",
                 Headers = [ Authorization = "Bearer " & AccessTok, Accept = "application/json" ],
                 Query = [ limit = "50" ],
                 Timeout = #duration(0,0,90,0),
                 ManualStatusHandling = {400,401,403,404,409,415,429,500,502,503,504}
               ]),
  DataStatus = Value.Metadata(DataResp)[Response.Status]?,
  DataText   = try Text.FromBinary(DataResp, TextEncoding.Utf8) otherwise "",
  DataJsonTry = try Json.Document(DataResp),

  Json =
      if DataStatus <> 200 or DataJsonTry[HasError] then
          error "Data call failed. Status=" & Text.From(DataStatus) &
                " Body=" & Text.Start(DataText, 400)
      else
          DataJsonTry[Value],

  Rows =
      if Value.Is(Json, type list) then Json
      else if Record.HasFields(Json, "data") then Json[data]
      else if Record.HasFields(Json, "results") then Json[results]
      else if Record.HasFields(Json, "items") then Json[items]
      else error "Could not find a rows list. Top level keys: " &
                 (if Value.Is(Json, type record)
                  then Text.Combine(Record.FieldNames(Json), ", ")
                  else Value.ToText(Value.Type(Json))),

  Out =
      if Value.Is(Rows, type list) then
          if List.Count(Rows)=0 then #table({}, {}) else Table.FromRecords(Rows)
      else if Value.Is(Rows, type record) then
          Table.FromRecords({Rows})
      else
          error "Rows is neither a list nor a record."
in
  Out
