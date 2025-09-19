# ACLED Power BI query for ACLED API with OAuth

This repository contains the Power Query M script that retrieves ACLED data from the public API using OAuth password credentials. It also contains set up notes for Power BI Desktop.

## Contents

- src/PowerQuery/ACLED_Read.pq  
- src/PowerQuery/Parameters.sample.pq  
- docs folder for any extra notes

## Local set up

1. Copy `src/PowerQuery/Parameters.sample.pq` to `src/PowerQuery/Parameters.local.pq`.
2. Edit the three values inside the new file.
3. In Power BI Desktop open Power Query and either paste the content of `ACLED_Read.pq` into a blank query or use `Power Query file` import if you keep a template.
4. For `https://acleddata.com` set data source credentials to Anonymous.
5. In Current File privacy settings you can choose Ignore Privacy Levels in Desktop during development. The query uses a single root url and RelativePath to remain safe for service refresh.

## Notes for refresh

- The token request and the data request share the same root so the privacy engine does not block.
- If Close and Apply fails the query returns a clear status and body preview to help troubleshoot.

## Security

Do not commit real credentials. Only commit the `Parameters.sample.pq` file. Your `Parameters.local.pq` is in `.gitignore`.
