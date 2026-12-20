
import { getStore } from "@netlify/blobs";

const store = getStore("karuarasa-project");

const emptyState = {
  reports: [],
  schedules: {},
  complaints: [],
  expenses: []
};

export default async (req) => {
  if (req.method === "GET") {
    const saved = await store.get("state", { type: "json" });

    const state = {
      ...emptyState,
      ...(saved || {}),
      reports: Array.isArray(saved?.reports) ? saved.reports : [],
      schedules:
        saved?.schedules && typeof saved.schedules === "object"
          ? saved.schedules
          : {},
      complaints: Array.isArray(saved?.complaints)
        ? saved.complaints
        : [],
      expenses: Array.isArray(saved?.expenses)
        ? saved.expenses
        : []
    };

    return Response.json(state, {
      headers: { "Cache-Control": "no-store" }
    });
  }

  if (req.method === "POST") {
    let body;

    try {
      body = await req.json();
    } catch {
      return Response.json(
        { error: "Invalid JSON" },
        { status: 400 }
      );
    }

    if (
      !Array.isArray(body.reports) ||
      !body.schedules ||
      typeof body.schedules !== "object" ||
      Array.isArray(body.schedules)
    ) {
      return Response.json(
        { error: "Invalid data" },
        { status: 400 }
      );
    }

    if (
      body.complaints !== undefined &&
      !Array.isArray(body.complaints)
    ) {
      return Response.json(
        { error: "Invalid complaints data" },
        { status: 400 }
      );
    }

    if (
      body.expenses !== undefined &&
      !Array.isArray(body.expenses)
    ) {
      return Response.json(
        { error: "Invalid expenses data" },
        { status: 400 }
      );
    }

    const current = (await store.get("state", { type: "json" })) || {};

    const updatedState = {
      reports: body.reports,
      schedules: body.schedules,
      complaints: body.complaints ?? current.complaints ?? [],
      expenses: body.expenses ?? current.expenses ?? [],
      updatedAt: new Date().toISOString()
    };

    await store.setJSON("state", updatedState);

    return Response.json({
      ok: true,
      updatedAt: updatedState.updatedAt
    });
  }

  return new Response("Method not allowed", {
    status: 405,
    headers: { Allow: "GET, POST" }
  });
};
