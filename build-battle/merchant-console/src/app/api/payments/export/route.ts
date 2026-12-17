import { filterPayments, parseFilters, sortPayments } from "@/data/queries"
import {
  exportFilename,
  parseExportColumns,
  parseExportScope,
  toCsv,
} from "@/lib/csv"
import { NextRequest, NextResponse } from "next/server"

const badRequest = (message: string) =>
  NextResponse.json({ error: { message } }, { status: 400 })

/**
 * Exports the payments table as CSV.
 *
 * `columns` picks which columns ship, in order; card last four is off by
 * default. `scope` is `filter` (the active filters, the default) or `all`.
 * Both are validated before anything else runs. Filtering goes through the
 * one query builder; the export is never paginated.
 */
export function GET(request: NextRequest) {
  const params = request.nextUrl.searchParams

  const scope = parseExportScope(params.get("scope"))
  if (!scope) return badRequest("Scope must be 'filter' or 'all'.")

  const columns = parseExportColumns(params.get("columns"))
  if (!columns) {
    return badRequest("Choose at least one column, using only known column names.")
  }

  const filters = parseFilters(scope === "all" ? new URLSearchParams() : params)
  const rows = sortPayments(
    filterPayments(filters),
    filters.sort,
    filters.direction,
  )

  // Only validated values reach the filename: the scope, or a status that
  // parseFilters has already checked against its allowlist.
  const { status, merchantId, search, from, to } = filters
  const narrowed = Boolean(merchantId || search || from || to)
  const label =
    status && status !== "all"
      ? status
      : narrowed
        ? "filtered"
        : "all"

  return new Response(toCsv(rows, columns), {
    headers: {
      "content-type": "text/csv; charset=utf-8",
      "content-disposition": `attachment; filename="${exportFilename(new Date(), label)}"`,
    },
  })
}
