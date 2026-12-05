/* Catálogo de skills — comportamento em JS puro.
   Depende de data/catalog.json servido por HTTP. */
(() => {
  "use strict";

  const site = document.querySelector("[data-site]");
  if (!site) return;

  const $ = (sel, root = document) => root.querySelector(sel);
  const $$ = (sel, root = document) => Array.from(root.querySelectorAll(sel));

  const TIPOS = {
    skills: "Skills",
    agents: "Agentes",
    commands: "Comandos",
    mcps: "MCPs",
    plugins: "Plugins"
  };

  const CATEGORIAS = {
    frontend: "frontend",
    backend: "backend",
    mobile: "mobile",
    ia: "ia",
    dados: "dados",
    devops: "devops",
    qualidade: "qualidade",
    produto: "produto",
    meta: "meta",
    seguranca: "segurança"
  };

  const PAGINA = 24;
  const estado = {
    itens: [],
    tipo: "all",
    categoria: "all",
    q: "",
    visiveis: PAGINA,
    carregando: true,
    erro: null
  };

  /* ---------------- tema ---------------- */
  const THEMES = ["system", "light", "dark"];
  const THEME_LABEL = {
    system: "Tema do sistema",
    light: "Tema claro",
    dark: "Tema escuro"
  };

  function lerTemaSalvo() {
    try {
      return localStorage.getItem("opencode-theme");
    } catch {
      return null;
    }
  }

  function salvarTema(t) {
    try {
      localStorage.setItem("opencode-theme", t);
    } catch {
      /* armazenamento bloqueado: segue sem persistir */
    }
  }

  function temaAtual() {
    const q = new URLSearchParams(location.search).get("tema");
    if (THEMES.includes(q)) return q;
    const t = lerTemaSalvo();
    return THEMES.includes(t) ? t : "system";
  }

  function aplicarTema(t, persistir = true) {
    site.dataset.theme = t;
    if (persistir) {
      salvarTema(t);
      const url = new URL(location.href);
      if (url.searchParams.has("tema")) {
        url.searchParams.delete("tema");
        history.replaceState(null, "", url.pathname + url.search);
      }
    }
    document.querySelectorAll('meta[name="theme-color"]').forEach((m) => {
      const escuro = t === "dark" || (t !== "light" && m.media.includes("dark"));
      m.content = escuro ? "#0c0c0c" : "#fbfbfb";
    });
    const toggle = $("[data-component='theme-toggle'] [data-slot='cycle']");
    if (toggle) {
      const proximo = THEMES[(THEMES.indexOf(t) + 1) % THEMES.length];
      toggle.setAttribute("aria-label", `${THEME_LABEL[t]}. Mudar para ${THEME_LABEL[proximo].toLowerCase()}`);
      $$("[data-slot='icon']", toggle).forEach((el, i) => {
        if (i === THEMES.indexOf(t)) el.setAttribute("data-current", "");
        else el.removeAttribute("data-current");
      });
    }
  }

  function ligarTema() {
    const toggle = $("[data-component='theme-toggle'] [data-slot='cycle']");
    if (toggle) {
      toggle.addEventListener("click", () => {
        const atual = THEMES.includes(site.dataset.theme) ? site.dataset.theme : temaAtual();
        aplicarTema(THEMES[(THEMES.indexOf(atual) + 1) % THEMES.length]);
      });
    }
    aplicarTema(temaAtual(), false);
  }

  /* ---------------- menu mobile ---------------- */
  function ligarMenu() {
    const botao = $("[data-component='menu-toggle']");
    const sheet = $("#site-menu");
    if (!botao || !sheet) return;

    const frame = $("main");
    const footer = $("footer");
    const skip = $("[data-component='skip-link']");
    const topbarLogo = $("[data-component='topbar'] [data-slot='logo']");
    const topbarGithub = $("[data-component='topbar'] [data-component='github-link']");
    const foraDoPainel = [frame, footer, skip, topbarLogo, topbarGithub].filter(Boolean);

    function abrir(aberto, devolverFoco = false) {
      botao.setAttribute("aria-expanded", String(aberto));
      botao.setAttribute("aria-label", aberto ? "Fechar menu" : "Abrir menu");
      if (aberto) {
        sheet.setAttribute("data-open", "");
        document.documentElement.style.overflow = "hidden";
        foraDoPainel.forEach((el) => el.setAttribute("inert", ""));
        const primeiro = sheet.querySelector("a");
        if (primeiro) primeiro.focus();
      } else {
        sheet.removeAttribute("data-open");
        document.documentElement.style.overflow = "";
        foraDoPainel.forEach((el) => el.removeAttribute("inert"));
        if (devolverFoco) botao.focus();
      }
    }

    botao.addEventListener("click", () => abrir(botao.getAttribute("aria-expanded") !== "true"));
    sheet.addEventListener("click", (e) => {
      if (e.target.closest("a")) {
        abrir(false);
        return;
      }
      if (!e.target.closest('[data-slot="panel"]')) abrir(false, true);
    });
    document.addEventListener("keydown", (e) => {
      if (e.key === "Escape" && botao.getAttribute("aria-expanded") === "true") {
        abrir(false, true);
        return;
      }
      if (e.key !== "Tab" || botao.getAttribute("aria-expanded") !== "true") return;
      const focaveis = $$(
        'a[href], button:not([disabled]), input:not([disabled]), [tabindex]:not([tabindex="-1"])',
        sheet
      ).filter((el) => el.offsetParent !== null);
      if (!focaveis.length) return;
      const primeiro = focaveis[0];
      const ultimo = focaveis[focaveis.length - 1];
      if (e.shiftKey && document.activeElement === primeiro) {
        e.preventDefault();
        ultimo.focus();
      } else if (!e.shiftKey && document.activeElement === ultimo) {
        e.preventDefault();
        primeiro.focus();
      }
    });
    window.matchMedia("(min-width: 60rem)").addEventListener("change", (e) => {
      if (e.matches) abrir(false, true);
    });
  }

  /* ---------------- URL ---------------- */
  function lerURL() {
    const raw = location.hash.replace(/^#/, "");
    if (!raw) return;
    const [rota, query] = raw.split("?");
    if (rota !== "catalogo" || !query) return;
    const params = new URLSearchParams(query);
    const tipo = params.get("tipo");
    const categoria = params.get("categoria");
    const q = params.get("q");
    if (tipo && (tipo === "all" || Object.hasOwn(TIPOS, tipo))) estado.tipo = tipo;
    if (categoria && (categoria === "all" || Object.hasOwn(CATEGORIAS, categoria))) estado.categoria = categoria;
    if (q) {
      estado.q = q;
      const input = $("#catalog-search");
      if (input) input.value = q;
    }
    estado.visiveis = PAGINA;
  }

  function escreverURL() {
    if (location.hash) {
      history.replaceState(null, "", location.pathname + location.search);
    }
  }

  const movimento = () =>
    window.matchMedia("(prefers-reduced-motion: reduce)").matches ? "auto" : "smooth";

  function navegarPara(hash) {
    const raw = String(hash || "").replace(/^#/, "");
    if (!raw) return false;
    const [rota, query] = raw.split("?");
    if (rota === "catalogo") {
      estado.tipo = "all";
      estado.categoria = "all";
      estado.q = "";
      const inputBusca = $("#catalog-search");
      if (inputBusca) inputBusca.value = "";
      if (query) {
        const params = new URLSearchParams(query);
        const tipo = params.get("tipo");
        const categoria = params.get("categoria");
        const termo = params.get("q");
        if (tipo && (tipo === "all" || Object.hasOwn(TIPOS, tipo))) estado.tipo = tipo;
        if (categoria && (categoria === "all" || Object.hasOwn(CATEGORIAS, categoria))) estado.categoria = categoria;
        if (termo !== null) {
          estado.q = termo;
          if (inputBusca) inputBusca.value = termo;
        }
      }
      estado.visiveis = PAGINA;
      render();
    }
    const destino = document.getElementById(rota);
    if (destino) {
      destino.scrollIntoView({ behavior: movimento(), block: "start" });
      const alvo = destino.querySelector("h1, h2, h3") || destino;
      if (!alvo.hasAttribute("tabindex")) alvo.setAttribute("tabindex", "-1");
      alvo.focus({ preventScroll: true });
    }
    escreverURL();
    return Boolean(destino);
  }

  function ligarNavegacao() {
    document.addEventListener("click", (e) => {
      if (e.defaultPrevented || e.button !== 0 || e.metaKey || e.ctrlKey || e.shiftKey || e.altKey) return;
      const link = e.target.closest('a[href^="#"]');
      if (!link) return;
      if (link.getAttribute("data-component") === "skip-link") return;
      const href = link.getAttribute("href");
      if (!href || href === "#") return;
      e.preventDefault();
      navegarPara(href);
    });
  }

  function aplicarHashInicial() {
    if (!location.hash) return;
    const rota = location.hash.replace(/^#/, "").split("?")[0];
    const destino = document.getElementById(rota);
    if (!destino) {
      escreverURL();
      return;
    }
    const ir = () => {
      destino.scrollIntoView({ block: "start" });
      escreverURL();
    };
    if (document.readyState === "complete") {
      setTimeout(ir, 0);
    } else {
      window.addEventListener("load", () => setTimeout(ir, 0), { once: true });
    }
  }

  /* ---------------- dados ---------------- */
  function normalizar(catalogo) {
    const lista = [];
    const grupos = [
      ["skills", catalogo.skills || []],
      ["agents", catalogo.agents || []],
      ["commands", catalogo.commands || []],
      ["mcps", catalogo.mcps || []],
      ["plugins", catalogo.plugins || []]
    ];
    const urlSegura = (valor) => {
      try {
        const u = new URL(String(valor));
        return u.protocol === "https:" ? u.href : "https://github.com/RamonMods/skills";
      } catch {
        return "https://github.com/RamonMods/skills";
      }
    };
    for (const [tipo, itens] of grupos) {
      if (!Array.isArray(itens)) continue;
      for (const item of itens) {
        if (!item || typeof item !== "object") continue;
        lista.push({
          tipo,
          slug: item.slug || "",
          nome: item.nome || item.slug || "Sem nome",
          descricao: item.descricao_curta || item.descricao || "",
          categoria: CATEGORIAS[item.categoria] ? item.categoria : "meta",
          tags: Array.isArray(item.tags) ? item.tags : [],
          origem: item.origem || "local",
          url: urlSegura(item.upstream_url || "https://github.com/RamonMods/skills"),
          destaque: Boolean(item.destaque)
        });
      }
    }
    return lista;
  }

  function buscar(item, termo) {
    if (!termo) return true;
    const normal = (s) =>
      String(s)
        .toLowerCase()
        .normalize("NFD")
        .replace(/[\u0300-\u036f]/g, "")
        .replace(/[-_]+/g, " ");
    const alvo = normal(
      [
        item.nome,
        item.slug,
        item.descricao,
        item.categoria,
        item.origem,
        TIPOS[item.tipo],
        ...item.tags
      ].join(" ")
    );
    return normal(termo)
      .split(/\s+/)
      .filter(Boolean)
      .every((parte) => alvo.includes(parte));
  }

  function filtrar() {
    return estado.itens.filter(
      (item) =>
        (estado.tipo === "all" || item.tipo === estado.tipo) &&
        (estado.categoria === "all" || item.categoria === estado.categoria) &&
        buscar(item, estado.q)
    );
  }

  /* ---------------- render ---------------- */
  function escapar(texto) {
    return String(texto)
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;")
      .replace(/'/g, "&#39;");
  }

  function cardHTML(item) {
    const tags = item.tags.slice(0, 4).map((t) => `<span title="${escapar(t)}">${escapar(t)}</span>`).join("");
    return `<li class="catalog-card" data-tipo="${item.tipo}" data-categoria="${item.categoria}">
<a href="${escapar(item.url)}" target="_blank" rel="noopener noreferrer" aria-label="${escapar(item.nome)} (${TIPOS[item.tipo] || item.tipo})">
<div class="catalog-card-head"><span class="catalog-card-tipo">${TIPOS[item.tipo] || item.tipo}</span><span class="catalog-card-origem">${escapar(item.origem)}</span></div>
<h3>${escapar(item.nome)}</h3>
<p>${escapar(item.descricao)}</p>
${tags ? `<div class="catalog-card-tags">${tags}</div>` : ""}
<div class="catalog-card-meta"><span class="catalog-card-cat">${escapar(CATEGORIAS[item.categoria] || item.categoria)}</span><span class="catalog-card-arrow" aria-hidden="true">abrir origem ↗</span></div>
</a></li>`;
  }

  function render() {
    const grid = $("#catalog-grid");
    const status = $("#catalog-status");
    const more = $("#catalog-more");
    if (!grid) return;
    if (estado.carregando) {
      grid.innerHTML = `<li class="catalog-empty">Carregando catálogo…</li>`;
      if (status) status.textContent = "Carregando catálogo…";
      if (more) more.hidden = true;
      return;
    }
    if (estado.erro) {
      grid.innerHTML = `<li class="catalog-empty">Não foi possível carregar o catálogo (${escapar(estado.erro.message)}). Abra o site por um servidor HTTP, não por file://.</li>`;
      if (status) status.textContent = "Falha ao carregar";
      if (more) more.hidden = true;
      return;
    }
    grid.removeAttribute("aria-busy");

    const resultado = filtrar();
    const mostrados = resultado.slice(0, estado.visiveis);

    if (!mostrados.length) {
      grid.innerHTML = `<li class="catalog-empty">Nenhum item encontrado. Tente outro termo ou limpe os filtros.</li>`;
    } else {
      grid.innerHTML = mostrados.map(cardHTML).join("");
    }

    if (status) {
      const total = estado.itens.length;
      status.innerHTML =
        resultado.length === total
          ? `<strong>${total}</strong> itens`
          : `<strong>${resultado.length}</strong> de ${total} itens`;
    }

    $$("[data-count]").forEach((el) => {
      const chave = el.dataset.count;
      el.textContent = String(
        chave === "all" ? estado.itens.length : estado.itens.filter((i) => i.tipo === chave).length
      );
    });

    if (more) {
      const focado = document.activeElement === more;
      more.hidden = resultado.length <= estado.visiveis;
      more.textContent = `Mostrar mais (${Math.max(0, resultado.length - estado.visiveis)})`;
      if (more.hidden && focado) {
        const ultimo = grid.querySelector(".catalog-card:last-child a");
        if (ultimo) ultimo.focus();
      }
    }

    $$("#filtro-tipo button").forEach((b) => {
      b.setAttribute("aria-pressed", String(b.dataset.tipo === estado.tipo));
    });
    $$("#filtro-categoria button").forEach((b) => {
      b.setAttribute("aria-pressed", String(b.dataset.categoria === estado.categoria));
    });
  }

  /* ---------------- eventos ---------------- */
  function ligarControles() {
    const input = $("#catalog-search");
    const limpar = $(".catalog-clear");
    let timer = null;
    const atualizarLimpar = () => {
      if (!input) return;
      const caixa = input.closest(".catalog-search");
      if (caixa) caixa.toggleAttribute("data-preenchida", Boolean(input.value));
      if (limpar) limpar.hidden = !input.value;
    };
    if (input) {
      input.addEventListener("input", () => {
        atualizarLimpar();
        clearTimeout(timer);
        timer = setTimeout(() => {
          estado.q = input.value;
          estado.visiveis = PAGINA;
          render();
          escreverURL();
        }, 120);
      });
      input.addEventListener("keydown", (e) => {
        if (e.key === "Escape") {
          input.value = "";
          estado.q = "";
          estado.visiveis = PAGINA;
          render();
          escreverURL();
          atualizarLimpar();
        }
      });
    }
    if (limpar && input) {
      limpar.addEventListener("click", () => {
        clearTimeout(timer);
        input.value = "";
        estado.q = "";
        estado.visiveis = PAGINA;
        render();
        escreverURL();
        atualizarLimpar();
        input.focus();
      });
    }

    $$("#filtro-tipo button").forEach((botao) => {
      botao.addEventListener("click", () => {
        estado.tipo = botao.dataset.tipo;
        estado.visiveis = PAGINA;
        render();
        escreverURL();
      });
    });

    $$("#filtro-categoria button").forEach((botao) => {
      botao.addEventListener("click", () => {
        estado.categoria = botao.dataset.categoria;
        estado.visiveis = PAGINA;
        render();
        escreverURL();
      });
    });

    const more = $("#catalog-more");
    if (more) {
      more.addEventListener("click", () => {
        clearTimeout(timer);
        if (input && input.value !== estado.q) {
          estado.q = input.value;
          estado.visiveis = PAGINA;
        }
        estado.visiveis += PAGINA;
        render();
        escreverURL();
      });
    }

    document.addEventListener("keydown", (e) => {
      const alvo = e.target;
      const digitando =
        alvo instanceof HTMLElement &&
        (alvo.tagName === "INPUT" || alvo.tagName === "TEXTAREA" || alvo.isContentEditable);
      if (digitando) return;
      const menu = $("[data-component='menu-toggle']");
      if (menu && menu.getAttribute("aria-expanded") === "true") return;
      if (e.key === "/" || ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === "k")) {
        const busca = $("#catalog-search");
        if (busca) {
          e.preventDefault();
          document.getElementById("catalogo")?.scrollIntoView({ behavior: movimento(), block: "start" });
          busca.focus({ preventScroll: true });
        }
      }
    });

    window.addEventListener("hashchange", () => {
      if (!location.hash.startsWith("#catalogo")) return;
      estado.tipo = "all";
      estado.categoria = "all";
      estado.q = "";
      const inputBusca = $("#catalog-search");
      if (inputBusca) inputBusca.value = "";
      lerURL();
      render();
      if (location.hash.startsWith("#catalogo")) {
        document.getElementById("catalogo")?.scrollIntoView({ behavior: movimento(), block: "start" });
      }
      escreverURL();
    });
  }

  /* ---------------- carrossel de categorias ---------------- */
  function ligarCarrossel() {
    const track = $("#products-track");
    if (!track) return;
    const botoes = $$("[data-component='carousel-arrows'] button");
    if (botoes.length < 2) return;
    const [prev, next] = botoes;
    const passo = () => {
      const card = track.querySelector("[data-component='product-card']");
      return card ? card.getBoundingClientRect().width + 16 : 320;
    };
    prev.addEventListener("click", () => track.scrollBy({ left: -passo(), behavior: movimento() }));
    next.addEventListener("click", () => track.scrollBy({ left: passo(), behavior: movimento() }));

    const atualizar = () => {
      const max = track.scrollWidth - track.clientWidth - 2;
      prev.setAttribute("aria-disabled", String(track.scrollLeft <= 2));
      next.setAttribute("aria-disabled", String(track.scrollLeft >= max));
    };
    track.addEventListener("scroll", atualizar, { passive: true });
    window.addEventListener("resize", atualizar);
    atualizar();
  }

  /* placeholder curto quando o campo nao cabe no mobile */
  function ligarPlaceholder() {
    const campo = $("#catalog-search");
    if (!campo) return;
    const curto = "Buscar…";
    const completo = campo.getAttribute("placeholder") || "";
    const mq = window.matchMedia("(max-width: 40rem)");
    const aplicar = () => {
      campo.setAttribute("placeholder", mq.matches ? curto : completo);
    };
    mq.addEventListener("change", aplicar);
    aplicar();
  }

  /* ---------------- boot ---------------- */
  async function iniciar() {
    ligarTema();
    ligarMenu();
    ligarCarrossel();
    ligarPlaceholder();
    lerURL();
    ligarNavegacao();
    ligarControles();

    const grid = $("#catalog-grid");
    const status = $("#catalog-status");
    if (grid) {
      grid.setAttribute("aria-busy", "true");
      if (!grid.querySelector(".catalog-card")) {
        grid.innerHTML = `<li class="catalog-empty">Carregando catálogo…</li>`;
      }
    }
    if (status) status.textContent = "Carregando catálogo…";

    estado.carregando = true;
    estado.erro = null;
    try {
      const resposta = await fetch("data/catalog.json");
      if (!resposta.ok) throw new Error("HTTP " + resposta.status);
      const catalogo = await resposta.json();
      if (!catalogo || typeof catalogo !== "object" || Array.isArray(catalogo)) {
        throw new Error("formato inesperado");
      }
      estado.carregando = false;
      estado.erro = null;
      estado.itens = normalizar(catalogo);
      const hashInicial = String(window.location.hash || "");
      if (!hashInicial.startsWith("#catalogo") && grid) {
        const preRenderizados = grid.querySelectorAll(".catalog-card").length;
        if (preRenderizados === estado.itens.length) estado.visiveis = estado.itens.length;
      }
      render();
    } catch (erro) {
      estado.carregando = false;
      estado.erro = erro;
      if (grid) {
        grid.removeAttribute("aria-busy");
        grid.innerHTML = `<li class="catalog-empty">Não foi possível carregar o catálogo (${escapar(erro.message)}). Abra o site por um servidor HTTP, não por file://.</li>`;
      }
      if (status) status.textContent = "Falha ao carregar";
      console.error("Catálogo:", erro);
    }

    aplicarHashInicial();
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", iniciar);
  } else {
    iniciar();
  }
})();
