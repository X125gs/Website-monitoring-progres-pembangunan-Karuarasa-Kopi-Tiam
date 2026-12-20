
import { getStore } from "@netlify/blobs";

const store = getStore("karuarasa-project");

const emptyState = {
  reports: [],
  schedules: {},
  complaints: [],
  expenses: []
};

function normalizeExpenses(value) {
  if (!Array.isArray(value)) return [];

  return value
    .filter((item) => item && typeof item === "object" && !Array.isArray(item))
    .map((item, index) => {
      const amount = Number(item.amount ?? 0);

      return {
        ...item,
        id: String(item.id ?? `cash-${index + 1}`),
        date: String(item.date ?? ""),
        type: item.type === "in" ? "in" : "out",
        category: String(item.category ?? ""),
        description: String(item.description ?? ""),
        amount: Number.isFinite(amount) && amount >= 0 ? amount : 0,
        note: String(item.note ?? "")
      };
    });
}

function normalizeState(saved) {
  const source = saved && typeof saved === "object" ? saved : {};

  return {
    ...emptyState,
    ...source,
    reports: Array.isArray(source.reports) ? source.reports : [],
    schedules:
      source.schedules &&
      typeof source.schedules === "object" &&
      !Array.isArray(source.schedules)
        ? source.schedules
        : {},
    complaints: Array.isArray(source.complaints)
      ? source.complaints
      : [],
    expenses: normalizeExpenses(source.expenses)
  };
}

export default async (req) => {
  if (req.method === "GET") {
    try {
      const saved = await store.get("state", { type: "json" });
      const state = normalizeState(saved);

      return Response.json(state, {
        headers: {
          "Cache-Control": "no-store, no-cache, must-revalidate"
        }
      });
    } catch (error) {
      console.error("GET project-data failed:", error);

      return Response.json(
        { error: "Gagal membaca data proyek." },
        { status: 500 }
      );
    }
  }

  if (req.method === "POST") {
    let body;

    try {
      body = await req.json();
    } catch {
      return Response.json(
        { error: "Invalid JSON." },
        { status: 400 }
      );
    }

    if (
      !body ||
      !Array.isArray(body.reports) ||
      !body.schedules ||
      typeof body.schedules !== "object" ||
      Array.isArray(body.schedules)
    ) {
      return Response.json(
        { error: "Invalid reports or schedules data." },
        { status: 400 }
      );
    }

    if (
      body.complaints !== undefined &&
      !Array.isArray(body.complaints)
    ) {
      return Response.json(
        { error: "Invalid complaints data." },
        { status: 400 }
      );
    }

    if (
      body.expenses !== undefined &&
      !Array.isArray(body.expenses)
    ) {
      return Response.json(
        { error: "Invalid cash transaction data." },
        { status: 400 }
      );
    }

    if (
      body.expenses !== undefined &&
      body.expenses.some(
        (item) =>
          !item ||
          typeof item !== "object" ||
          Array.isArray(item) ||
          !Number.isFinite(Number(item.amount)) ||
          Number(item.amount) < 0 ||
          (item.type !== undefined &&
            item.type !== "in" &&
            item.type !== "out")
      )
    ) {
      return Response.json(
        { error: "One or more cash transactions are invalid." },
        { status: 400 }
      );
    }

    try {
      const currentSaved = await store.get("state", { type: "json" });
      const current = normalizeState(currentSaved);

      const updatedState = {
        ...current,
        reports: body.reports,
        schedules: body.schedules,
        complaints:
          body.complaints !== undefined
            ? body.complaints
            : current.complaints,
        expenses:
          body.expenses !== undefined
            ? normalizeExpenses(body.expenses)
            : current.expenses,
        updatedAt: new Date().toISOString()
      };

      await store.setJSON("state", updatedState);

      return Response.json(
        {
          ok: true,
          updatedAt: updatedState.updatedAt,
          counts: {
            reports: updatedState.reports.length,
            complaints: updatedState.complaints.length,
            expenses: updatedState.expenses.length
          }
        },
        {
          headers: { "Cache-Control": "no-store" }
        }
      );
    } catch (error) {
      console.error("POST project-data failed:", error);

      return Response.json(
        { error: "Gagal menyimpan data proyek." },
        { status: 500 }
      );
    }
  }

  return new Response("Method not allowed.", {
    status: 405,
    headers: {
      Allow: "GET, POST",
      "Cache-Control": "no-store"
    }
  });
};
