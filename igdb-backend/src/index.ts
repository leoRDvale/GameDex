
interface Env {
  TWITCH_CLIENT_ID: string;
  TWITCH_CLIENT_SECRET: string;
}

interface TwitchTokenResponse {
  access_token: string;
  expires_in: number;
  token_type: string;
}

const IGDB_URL = "https://api.igdb.com/v4/games";
const TWITCH_TOKEN_URL = "https://id.twitch.tv/oauth2/token";

const GAME_FIELDS = `
  id,
  name,
  summary,
  first_release_date,
  rating,
  total_rating_count,
  cover.image_id,
  genres.name,
  platforms.name,
  videos.video_id,
  videos.name
`;

// Cache temporário do token enquanto a instância do Worker estiver ativa.
let cachedToken: string | null = null;
let tokenExpiresAt = 0;

function jsonResponse(
  data: unknown,
  status = 200,
): Response {
  return Response.json(data, {
    status,
    headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Methods": "GET, OPTIONS",
      "Access-Control-Allow-Headers": "Content-Type",
    },
  });
}

async function getTwitchToken(env: Env): Promise<string> {
  const now = Date.now();

  if (cachedToken && now < tokenExpiresAt) {
    return cachedToken;
  }

  const body = new URLSearchParams({
    client_id: env.TWITCH_CLIENT_ID,
    client_secret: env.TWITCH_CLIENT_SECRET,
    grant_type: "client_credentials",
  });

  const response = await fetch(TWITCH_TOKEN_URL, {
    method: "POST",
    headers: {
      "Content-Type": "application/x-www-form-urlencoded",
    },
    body,
  });

  if (!response.ok) {
    throw new Error("Falha ao autenticar na Twitch.");
  }

  const data = await response.json() as TwitchTokenResponse;

  cachedToken = data.access_token;

  // Renova o token 60 segundos antes do vencimento.
  tokenExpiresAt = now + (data.expires_in - 60) * 1000;

  return cachedToken;
}

async function igdbRequest(
  env: Env,
  query: string,
): Promise<unknown[]> {
  const token = await getTwitchToken(env);

  const response = await fetch(IGDB_URL, {
    method: "POST",
    headers: {
      "Client-ID": env.TWITCH_CLIENT_ID,
      Authorization: `Bearer ${token}`,
      "Content-Type": "text/plain",
    },
    body: query,
  });

  if (!response.ok) {
  const errorBody = await response.text();

  console.error("IGDB HTTP:", response.status);
  console.error("IGDB resposta:", errorBody);
  console.error("IGDB consulta:", query);

  throw new Error(`Erro na IGDB: HTTP ${response.status}`);
}

  return await response.json() as unknown[];
}

async function searchGames(
  request: Request,
  env: Env,
): Promise<Response> {
  const url = new URL(request.url);
  const search = url.searchParams.get("q")?.trim();

  if (!search || search.length < 2) {
    return jsonResponse({
      error: "Informe um termo de pesquisa com pelo menos 2 caracteres.",
    }, 400);
  }

  const limitParam = Number(url.searchParams.get("limit") ?? 20);
  const limit = Number.isFinite(limitParam)
    ? Math.min(Math.max(Math.floor(limitParam), 1), 50)
    : 20;

  // Escapa caracteres especiais para a consulta IGDB.
  const safeSearch = search
    .replace(/\\/g, "\\\\")
    .replace(/"/g, '\\"')
    .replace(/[\r\n]/g, " ");

  const query = `
    search "${safeSearch}";
    fields ${GAME_FIELDS};
    limit ${limit};
  `;

  const games = await igdbRequest(env, query);

  return jsonResponse({
    total: games.length,
    games,
  });
}

async function getPopularGames(
  request: Request,
  env: Env,
): Promise<Response> {
  const url = new URL(request.url);

  const limitParam = Number(url.searchParams.get("limit") ?? 20);

  const limit = Number.isFinite(limitParam)
    ? Math.min(Math.max(Math.floor(limitParam), 1), 50)
    : 20;

  const query = `
    fields ${GAME_FIELDS};
    where cover != null & total_rating_count > 0;
    sort total_rating_count desc;
    limit ${limit};
  `;

  const games = await igdbRequest(env, query);

  return jsonResponse({
    total: games.length,
    games,
  });
}

async function getGameById(
  id: string,
  env: Env,
): Promise<Response> {
  if (!/^\d+$/.test(id)) {
    return jsonResponse({
      error: "ID do jogo inválido.",
    }, 400);
  }

  const query = `
    fields ${GAME_FIELDS};
    where id = ${id};
    limit 1;
  `;

  const games = await igdbRequest(env, query);

  if (games.length === 0) {
    return jsonResponse({
      error: "Jogo não encontrado.",
    }, 404);
  }

  return jsonResponse(games[0]);
}

export default {
  async fetch(request, env): Promise<Response> {
    if (request.method === "OPTIONS") {
      return new Response(null, {
        status: 204,
        headers: {
          "Access-Control-Allow-Origin": "*",
          "Access-Control-Allow-Methods": "GET, OPTIONS",
          "Access-Control-Allow-Headers": "Content-Type",
        },
      });
    }

    if (request.method !== "GET") {
      return jsonResponse({
        error: "Método não permitido.",
      }, 405);
    }

    const url = new URL(request.url);
    const path = url.pathname.replace(/\/+$/, "") || "/";

    try {
      if (path === "/health") {
        return jsonResponse({
          status: "online",
          service: "Gamedex IGDB API",
        });
      }

      if (path === "/games") {
        return await searchGames(request, env);
      }
      if (path === "/games/popular") {
  return await getPopularGames(request, env);
}
      const gameMatch = path.match(/^\/games\/(\d+)$/);

      if (gameMatch) {
        return await getGameById(gameMatch[1], env);
      }

      return jsonResponse({
        error: "Rota não encontrada.",
      }, 404);
    } catch (error) {
  console.error("Erro ao consultar a IGDB:", error);

  return jsonResponse({
    error: "Não foi possível consultar a IGDB. Tente novamente.",
  }, 502);
}
  },
} satisfies ExportedHandler<Env>;
