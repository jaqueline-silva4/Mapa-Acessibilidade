import {
  type CSSProperties,
  type SubmitEvent,
  useEffect,
  useMemo,
  useState,
} from "react";
import { Link, useParams } from "react-router-dom";
import { AlertTriangle, ArrowLeft, Send, Settings, Star, X } from "lucide-react";
import AccessibilityBar from "../components/AccessibilityBar";
import { useAuth } from "../contexts/AuthContext";
import {
  CategoryIcon,
  type AccessibilityCategory,
  type AccessibilityPointImage,
} from "../components/AccessibilityResourcesManager";
import type { Tema } from "../layouts/MainLayout";
import {
  extractPaletteFromImage,
  type HarmonicLogoPalette,
} from "../utils/logoPalette";
import "./InstituicaoPublica.css";

interface PublicInstitution {
  id: number;
  name: string;
  unitName?: string | null;
  description: string;
  phone: string;
  email: string;
  street: string | null;
  number: string | null;
  neighborhood: string | null;
  city: string | null;
  state: string | null;
  zipCode: string | null;
  latitude: number | null;
  longitude: number | null;
  logoUrl: string | null;
  coverUrl: string | null;
  floorPlanUrl?: string | null;
  floorPlanAlt?: string | null;
  customDomain: string | null;
}

interface PublicAccessibilityPoint {
  id: number;
  categoryId: number;
  title: string;
  description: string;
  underReview?: boolean;
  category: AccessibilityCategory;
  images: AccessibilityPointImage[];
}

interface PublicReviewItem {
  id: number;
  authorName: string;
  rating: number;
  comment: string;
  createdAt: string;
}

type ReviewSort = "recent" | "highest" | "lowest" | "oldest";

function formatRating(value: number): string {
  return value.toFixed(1).replace(".", ",");
}

function formatReviewDate(iso: string): string {
  const date = new Date(iso);
  if (Number.isNaN(date.getTime())) return "";
  return new Intl.DateTimeFormat("pt-BR", {
    day: "2-digit",
    month: "short",
    year: "numeric",
  }).format(date);
}

function getInitialTema(): Tema {
  try {
    const saved = window.localStorage.getItem("tema");
    if (saved === "claro" || saved === "escuro") return saved;
  } catch {
    // ignore
  }
  return window.matchMedia?.("(prefers-color-scheme: dark)").matches
    ? "escuro"
    : "claro";
}

function InstituicaoPublica() {
  const { id } = useParams();
  const { isAuthenticated, user } = useAuth();
  const [highContrast, setHighContrast] = useState(false);
  const [fontScale, setFontScale] = useState(1);
  const [tema, setTemaEstado] = useState<Tema>(getInitialTema);
  const [institution, setInstitution] = useState<PublicInstitution | null>(
    null
  );
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [points, setPoints] = useState<PublicAccessibilityPoint[]>([]);
  const [availableCategories, setAvailableCategories] = useState<
    AccessibilityCategory[]
  >([]);
  const [selectedCategoryId, setSelectedCategoryId] = useState<number | null>(
    null
  );
  const [lightboxImage, setLightboxImage] =
    useState<AccessibilityPointImage | null>(null);
  const [reviews, setReviews] = useState<PublicReviewItem[]>([]);
  const [averageRating, setAverageRating] = useState(0);
  const [totalReviews, setTotalReviews] = useState(0);
  const [reviewSort, setReviewSort] = useState<ReviewSort>("recent");
  const [reviewRatingFilter, setReviewRatingFilter] = useState("");
  const [loadingReviews, setLoadingReviews] = useState(false);

  const [authorName, setAuthorName] = useState("");
  const [authorEmail, setAuthorEmail] = useState("");
  const [ratingInput, setRatingInput] = useState(5);
  const [commentInput, setCommentInput] = useState("");
  const [submittingReview, setSubmittingReview] = useState(false);
  const [reviewError, setReviewError] = useState<string | null>(null);
  const [reviewSuccess, setReviewSuccess] = useState<string | null>(null);

  const [extractedPalette, setExtractedPalette] = useState<{
    url: string;
    palette: HarmonicLogoPalette | null;
  } | null>(null);

  const setTema = (novoTema: Tema) => {
    setTemaEstado(novoTema);
    try {
      window.localStorage.setItem("tema", novoTema);
    } catch {
      // ignore
    }
  };

  useEffect(() => {
    document.documentElement.setAttribute("data-theme", tema);
  }, [tema]);

  useEffect(() => {
    document.documentElement.style.setProperty(
      "--font-scale",
      String(fontScale)
    );
    return () => {
      document.documentElement.style.removeProperty("--font-scale");
    };
  }, [fontScale]);

  useEffect(() => {
    let cancelled = false;
    async function load() {
      setLoading(true);
      setError(null);
      try {
        const [instRes, ptsRes, revRes] = await Promise.all([
          fetch(`/api/institutions/${id}`),
          fetch(`/api/institutions/${id}/points`),
          fetch(`/api/institutions/${id}/reviews?sort=recent`),
        ]);
        const data = await instRes.json().catch(() => ({}));
        if (!instRes.ok) {
          throw new Error(data.message || "Instituição não encontrada.");
        }
        const ptsData = await ptsRes.json().catch(() => ({}));
        const revData = await revRes.json().catch(() => ({}));
        if (!cancelled) {
          setInstitution(data);
          setPoints(Array.isArray(ptsData?.data) ? ptsData.data : []);
          setAvailableCategories(
            Array.isArray(ptsData?.availableCategories)
              ? ptsData.availableCategories
              : []
          );
          setReviews(Array.isArray(revData?.data) ? revData.data : []);
          setAverageRating(
            typeof revData?.averageRating === "number"
              ? revData.averageRating
              : 0
          );
          setTotalReviews(
            typeof revData?.totalReviews === "number" ? revData.totalReviews : 0
          );
          setSelectedCategoryId(null);
        }
      } catch (err) {
        if (!cancelled) {
          setError(
            err instanceof Error
              ? err.message
              : "Não foi possível carregar a instituição."
          );
        }
      } finally {
        if (!cancelled) setLoading(false);
      }
    }
    load();
    return () => {
      cancelled = true;
    };
  }, [id]);

  useEffect(() => {
    const logoUrl = institution?.logoUrl;
    if (!logoUrl) return;

    let cancelled = false;
    extractPaletteFromImage(logoUrl).then((palette) => {
      if (!cancelled) {
        setExtractedPalette({ url: logoUrl, palette });
      }
    });

    return () => {
      cancelled = true;
    };
  }, [institution?.logoUrl]);

  const fetchReviews = async (sortValue: ReviewSort, ratingValue: string) => {
    if (!id) return;
    setLoadingReviews(true);
    try {
      const params = new URLSearchParams({ sort: sortValue });
      if (ratingValue) {
        params.set("rating", ratingValue);
      }
      const res = await fetch(`/api/institutions/${id}/reviews?${params.toString()}`);
      const data = await res.json().catch(() => ({}));
      if (res.ok) {
        setReviews(Array.isArray(data?.data) ? data.data : []);
        if (typeof data?.averageRating === "number") {
          setAverageRating(data.averageRating);
        }
        if (typeof data?.totalReviews === "number") {
          setTotalReviews(data.totalReviews);
        }
      }
    } finally {
      setLoadingReviews(false);
    }
  };

  const handleReviewSubmit = async (e: SubmitEvent<HTMLFormElement>) => {
    e.preventDefault();
    if (!id) return;

    setReviewError(null);
    setReviewSuccess(null);

    const name = authorName.trim();
    const email = authorEmail.trim();
    const comment = commentInput.trim();

    if (name.length < 2) {
      setReviewError("Informe seu nome (mínimo de 2 caracteres).");
      return;
    }
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
      setReviewError("Informe um e-mail válido.");
      return;
    }
    if (!comment) {
      setReviewError("Escreva um comentário sobre a acessibilidade.");
      return;
    }

    setSubmittingReview(true);
    try {
      const res = await fetch(`/api/institutions/${id}/reviews`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          authorName: name,
          authorEmail: email,
          rating: ratingInput,
          comment,
        }),
      });
      const body = await res.json().catch(() => ({}));
      if (!res.ok) {
        setReviewError(
          body.message || "Não foi possível enviar sua avaliação. Tente novamente."
        );
        return;
      }

      if (typeof body.averageRating === "number") {
        setAverageRating(body.averageRating);
      }
      if (typeof body.totalReviews === "number") {
        setTotalReviews(body.totalReviews);
      }
      setAuthorName("");
      setAuthorEmail("");
      setRatingInput(5);
      setCommentInput("");
      setReviewSuccess("Avaliação registrada com sucesso! Obrigado por contribuir.");
      await fetchReviews(reviewSort, reviewRatingFilter);
    } catch {
      setReviewError("Erro de conexão ao enviar sua avaliação.");
    } finally {
      setSubmittingReview(false);
    }
  };

  const logoPalette =
    institution?.logoUrl && extractedPalette?.url === institution.logoUrl
      ? extractedPalette.palette
      : null;

  const paletteStyle = useMemo<CSSProperties | undefined>(() => {
    if (!logoPalette || highContrast) return undefined;
    return {
      "--inst-primary": logoPalette.primary,
      "--inst-primary-hover": logoPalette.primaryHover,
      "--inst-primary-deep": logoPalette.primaryDeep,
      "--inst-page-bg": logoPalette.pageBg,
      "--inst-tint-bg": logoPalette.tintBg,
      "--inst-border": logoPalette.border,
      "--inst-cover-gradient": logoPalette.coverGradient,
      "--inst-dark-page-bg": logoPalette.darkPageBg,
      "--inst-dark-surface": logoPalette.darkSurface,
      "--inst-dark-border": logoPalette.darkBorder,
      "--inst-dark-heading": logoPalette.darkHeading,
      "--inst-dark-tint-bg": logoPalette.darkTintBg,
    } as CSSProperties;
  }, [logoPalette, highContrast]);

  const renderTopBar = () => (
    <>
      <a className="skip-link" href="#conteudo-principal">
        Pular para o conteúdo principal
      </a>
      <AccessibilityBar
        highContrast={highContrast}
        setHighContrast={setHighContrast}
        fontScale={fontScale}
        setFontScale={setFontScale}
        tema={tema}
        setTema={setTema}
      />
      <header className="inst-publica-topbar">
        <div className="inst-publica-topbar-inner">
          <Link
            className="inst-publica-brand"
            to="/"
            aria-label="Acessa+ - Plataforma de Acessibilidade"
          >
            <img
              className="inst-publica-acessa-logo"
              src="/logo-acessa.png"
              alt="Acessa+"
            />
          </Link>
          <div className="inst-publica-topbar-acoes">
            <Link className="inst-publica-nav-link" to="/instituicoes">
              <ArrowLeft size={15} aria-hidden="true" />
              <span>Instituições</span>
            </Link>
            <Link className="inst-publica-nav-link" to="/mapa">
              <span>Mapa</span>
            </Link>
            {isAuthenticated && user?.role === "INSTITUTION" && (
              <Link
                className="inst-publica-nav-link"
                to="/instituicao/configuracoes"
              >
                <Settings size={15} aria-hidden="true" />
                <span>Meu Painel</span>
              </Link>
            )}
            <Link className="inst-publica-contato-btn" to="/#contato-home">
              Entre em contato
            </Link>
          </div>
        </div>
      </header>
    </>
  );

  const renderFooter = () => (
    <footer className="inst-publica-footer">
      <div className="inst-publica-footer-inner">
        <Link className="inst-publica-footer-brand" to="/">
          <img
            src="/favicon.png"
            alt=""
            aria-hidden="true"
            className="inst-publica-footer-icon"
          />
          <span>Acessa+</span>
          <span className="inst-publica-footer-sep" aria-hidden="true">
            ·
          </span>
          <span className="inst-publica-footer-tagline">
            Acessibilidade para todos
          </span>
        </Link>

        <p className="inst-publica-footer-copy">
          © {new Date().getFullYear()} Acessa+. Todos os direitos reservados.
        </p>
      </div>
    </footer>
  );

  if (loading) {
    return (
      <div
        className={`inst-publica-page ${highContrast ? "high-contrast" : ""}`}
      >
        {renderTopBar()}
        <main id="conteudo-principal" tabIndex={-1} className="inst-publica">
          <div className="inst-publica-container">
            <p className="inst-publica-estado">Carregando instituição...</p>
          </div>
        </main>
        {renderFooter()}
      </div>
    );
  }

  if (error || !institution) {
    return (
      <div
        className={`inst-publica-page ${highContrast ? "high-contrast" : ""}`}
      >
        {renderTopBar()}
        <main id="conteudo-principal" tabIndex={-1} className="inst-publica">
          <div className="inst-publica-container">
            <p className="inst-publica-erro" role="alert">
              {error || "Instituição não encontrada."}
            </p>
            <Link className="inst-publica-voltar" to="/">
              Ir para o Acessa+
            </Link>
          </div>
        </main>
        {renderFooter()}
      </div>
    );
  }

  const addressParts = [
    institution.street,
    institution.number ? `nº ${institution.number}` : null,
    institution.neighborhood,
    institution.city && institution.state
      ? `${institution.city}/${institution.state}`
      : institution.city || institution.state,
    institution.zipCode ? `CEP ${institution.zipCode}` : null,
  ].filter(Boolean);

  const hasCoordinates =
    institution.latitude !== null && institution.longitude !== null;

  const mapQuery = hasCoordinates
    ? `${institution.latitude},${institution.longitude}`
    : addressParts.length > 0
      ? addressParts.join(", ")
      : null;

  const mapsEmbedUrl = mapQuery
    ? `https://maps.google.com/maps?q=${encodeURIComponent(mapQuery)}&z=16&output=embed`
    : null;

  const mapsExternalUrl = mapQuery
    ? `https://www.google.com/maps?q=${encodeURIComponent(mapQuery)}`
    : null;

  const nameLength = institution.name.trim().length;
  const titleSizeClass =
    nameLength > 58
      ? "inst-publica-titulo--muito-longo"
      : nameLength > 38
        ? "inst-publica-titulo--longo"
        : "";

  return (
    <div
      className={`inst-publica-page ${highContrast ? "high-contrast" : ""}`}
      style={paletteStyle}
    >
      {renderTopBar()}
      <main id="conteudo-principal" tabIndex={-1} className="inst-publica">
        <header className="inst-publica-hero">
          <div className="inst-publica-capa">
            {institution.coverUrl ? (
              <img
                className="inst-publica-capa-img"
                src={institution.coverUrl}
                alt={`Foto de capa de ${institution.name}`}
              />
            ) : (
              <div className="inst-publica-capa-padrao" aria-hidden="true" />
            )}
            <div className="inst-publica-capa-scrim" aria-hidden="true" />

            <div className="inst-publica-perfil-barra">
              <div className="inst-publica-logo">
                {institution.logoUrl ? (
                  <img
                    src={institution.logoUrl}
                    alt={`Logo de ${institution.name}`}
                  />
                ) : (
                  <span aria-hidden="true">
                    {institution.name.slice(0, 2).toUpperCase()}
                  </span>
                )}
              </div>

              <div className={`inst-publica-titulo ${titleSizeClass}`.trim()}>
                <h1>{institution.name}</h1>
                <div className="inst-publica-meta">
                  {institution.unitName && (
                    <span className="inst-publica-unidade">
                      {institution.unitName}
                    </span>
                  )}
                  <span className="inst-publica-avaliacao-badge">
                    <Star
                      size={15}
                      fill={totalReviews > 0 ? "currentColor" : "none"}
                      strokeWidth={1.8}
                      aria-hidden="true"
                    />
                    {totalReviews > 0 ? (
                      <span>
                        {formatRating(averageRating)} · {totalReviews}{" "}
                        {totalReviews === 1 ? "avaliação" : "avaliações"}
                      </span>
                    ) : (
                      <span>Sem avaliações ainda</span>
                    )}
                  </span>
                </div>
              </div>
            </div>
          </div>
        </header>

        <div className="inst-publica-container">
          <div className="inst-publica-layout">
          <div className="inst-publica-principal">
            {institution.floorPlanUrl && (
              <article className="inst-publica-box inst-publica-planta-card">
                <div className="mapa-cabecalho">
                  <h2>Planta da Instituição</h2>
                  <button
                    type="button"
                    className="planta-ampliar-btn"
                    onClick={() =>
                      setLightboxImage({
                        id: -1,
                        imageUrl: institution.floorPlanUrl!,
                        altText:
                          institution.floorPlanAlt?.trim() ||
                          `Planta baixa de ${institution.name}`,
                      })
                    }
                  >
                    Ampliar planta
                  </button>
                </div>
                <button
                  type="button"
                  className="inst-publica-planta-btn"
                  onClick={() =>
                    setLightboxImage({
                      id: -1,
                      imageUrl: institution.floorPlanUrl!,
                      altText:
                        institution.floorPlanAlt?.trim() ||
                        `Planta baixa de ${institution.name}`,
                    })
                  }
                  aria-label="Ampliar planta da instituição"
                >
                  <img
                    src={institution.floorPlanUrl}
                    alt={
                      institution.floorPlanAlt?.trim() ||
                      `Planta baixa de ${institution.name}`
                    }
                  />
                </button>
              </article>
            )}

            <article className="inst-publica-box">
              <h2>Sobre a instituição</h2>
              <p className="inst-publica-descricao">
                {institution.description?.trim()
                  ? institution.description
                  : "Esta instituição ainda não adicionou uma descrição."}
              </p>
            </article>

            <article className="inst-publica-box">
              <div className="recursos-publicos-cabecalho">
                <h2>Recursos de Acessibilidade</h2>
                {points.length > 0 && (
                  <span className="recursos-publicos-total">
                    {points.length}{" "}
                    {points.length === 1 ? "recurso" : "recursos"}
                  </span>
                )}
              </div>

              {availableCategories.length > 0 && (
                <div
                  className="recursos-filtros-chips"
                  role="group"
                  aria-label="Filtrar recursos por categoria"
                >
                  <button
                    type="button"
                    className={`recurso-chip ${selectedCategoryId === null ? "ativo" : ""}`}
                    onClick={() => setSelectedCategoryId(null)}
                  >
                    Todos
                  </button>
                  {availableCategories.map((cat) => (
                    <button
                      key={cat.id}
                      type="button"
                      className={`recurso-chip ${selectedCategoryId === cat.id ? "ativo" : ""}`}
                      onClick={() => setSelectedCategoryId(cat.id)}
                    >
                      <CategoryIcon iconKey={cat.icon} size={14} />
                      <span>{cat.name}</span>
                    </button>
                  ))}
                </div>
              )}

              {points.length === 0 ? (
                <p className="inst-publica-vazio">
                  Esta instituição ainda não cadastrou recursos de
                  acessibilidade públicos.
                </p>
              ) : (
                <ul className="recursos-publicos-lista">
                  {points
                    .filter(
                      (point) =>
                        selectedCategoryId === null ||
                        point.categoryId === selectedCategoryId
                    )
                    .map((point) => (
                      <li key={point.id} className="recurso-publico-item">
                        <div className="recurso-publico-topo">
                          <span className="recurso-publico-cat">
                            <CategoryIcon
                              iconKey={point.category.icon}
                              size={14}
                            />
                            <span>{point.category.name}</span>
                          </span>
                          {point.underReview && (
                            <span className="recurso-publico-alerta">
                              <AlertTriangle size={13} aria-hidden="true" />
                              <span>Em verificação</span>
                            </span>
                          )}
                        </div>
                        <h3>{point.title}</h3>
                        <p>{point.description}</p>

                        {point.images.length > 0 && (
                          <div className="recurso-publico-galeria">
                            {point.images.map((img) => (
                              <button
                                key={img.id}
                                type="button"
                                className="recurso-publico-foto-btn"
                                onClick={() => setLightboxImage(img)}
                                aria-label={`Ampliar foto: ${img.altText}`}
                              >
                                <img src={img.imageUrl} alt={img.altText} />
                              </button>
                            ))}
                          </div>
                        )}
                      </li>
                    ))}
                </ul>
              )}
            </article>

            <article className="inst-publica-box">
              <div className="mapa-cabecalho">
                <h2>Localização no Mapa</h2>
                {mapsExternalUrl && (
                  <a
                    className="mapa-link-externo"
                    href={mapsExternalUrl}
                    target="_blank"
                    rel="noopener noreferrer"
                  >
                    Abrir no Google Maps
                  </a>
                )}
              </div>

              {mapsEmbedUrl ? (
                <div className="inst-publica-mapa-frame">
                  <iframe
                    title={`Mapa de localização de ${institution.name}`}
                    src={mapsEmbedUrl}
                    loading="lazy"
                    referrerPolicy="no-referrer-when-downgrade"
                    allowFullScreen
                  />
                </div>
              ) : (
                <p className="inst-publica-vazio">
                  Localização ainda não informada pela instituição.
                </p>
              )}
            </article>

            <article
              className="inst-publica-box"
              aria-labelledby="avaliacoes-publicas-titulo"
            >
              <div className="avaliacoes-publicas-cabecalho">
                <div>
                  <h2 id="avaliacoes-publicas-titulo">
                    Avaliações e Comentários
                  </h2>
                  <p className="avaliacoes-publicas-resumo">
                    {totalReviews === 0
                      ? "Seja a primeira pessoa a avaliar a acessibilidade deste local."
                      : `Nota média ${formatRating(averageRating)} de 5 com ${totalReviews} ${
                          totalReviews === 1 ? "avaliação" : "avaliações"
                        }.`}
                  </p>
                </div>

                <div className="avaliacoes-publicas-filtros">
                  <label>
                    <span className="sr-only">Ordenar avaliações</span>
                    <select
                      value={reviewSort}
                      onChange={(e) => {
                        const nextSort = e.target.value as ReviewSort;
                        setReviewSort(nextSort);
                        void fetchReviews(nextSort, reviewRatingFilter);
                      }}
                    >
                      <option value="recent">Mais recentes</option>
                      <option value="highest">Maior nota</option>
                      <option value="lowest">Menor nota</option>
                      <option value="oldest">Mais antigas</option>
                    </select>
                  </label>

                  <label>
                    <span className="sr-only">Filtrar por estrelas</span>
                    <select
                      value={reviewRatingFilter}
                      onChange={(e) => {
                        const nextRating = e.target.value;
                        setReviewRatingFilter(nextRating);
                        void fetchReviews(reviewSort, nextRating);
                      }}
                    >
                      <option value="">Todas as notas</option>
                      <option value="5">5 estrelas</option>
                      <option value="4">4 estrelas</option>
                      <option value="3">3 estrelas</option>
                      <option value="2">2 estrelas</option>
                      <option value="1">1 estrela</option>
                    </select>
                  </label>
                </div>
              </div>

              <form
                className="avaliacao-publica-form"
                onSubmit={handleReviewSubmit}
              >
                <h3>Deixe sua avaliação</h3>
                <div className="avaliacao-form-linha">
                  <div className="avaliacao-form-campo">
                    <label htmlFor="pub-review-name">Seu nome</label>
                    <input
                      id="pub-review-name"
                      type="text"
                      value={authorName}
                      onChange={(e) => setAuthorName(e.target.value)}
                      placeholder="Ex.: Maria Silva"
                      maxLength={120}
                      required
                    />
                  </div>
                  <div className="avaliacao-form-campo">
                    <label htmlFor="pub-review-email">Seu e-mail</label>
                    <input
                      id="pub-review-email"
                      type="email"
                      value={authorEmail}
                      onChange={(e) => setAuthorEmail(e.target.value)}
                      placeholder="seu@email.com"
                      maxLength={255}
                      required
                    />
                  </div>
                </div>

                <div className="avaliacao-form-campo">
                  <span id="pub-review-stars-label">Nota</span>
                  <div
                    className="avaliacao-estrelas-input"
                    role="group"
                    aria-labelledby="pub-review-stars-label"
                  >
                    {[1, 2, 3, 4, 5].map((starValue) => (
                      <button
                        key={starValue}
                        type="button"
                        className={`avaliacao-estrela-btn ${
                          starValue <= ratingInput ? "ativa" : ""
                        }`}
                        aria-label={`${starValue} ${
                          starValue === 1 ? "estrela" : "estrelas"
                        }`}
                        aria-pressed={ratingInput === starValue}
                        onClick={() => setRatingInput(starValue)}
                      >
                        <Star
                          size={20}
                          fill={
                            starValue <= ratingInput ? "currentColor" : "none"
                          }
                          strokeWidth={1.8}
                          aria-hidden="true"
                        />
                      </button>
                    ))}
                    <span className="avaliacao-nota-texto">
                      {ratingInput} de 5
                    </span>
                  </div>
                </div>

                <div className="avaliacao-form-campo">
                  <label htmlFor="pub-review-comment">Comentário</label>
                  <textarea
                    id="pub-review-comment"
                    rows={3}
                    value={commentInput}
                    onChange={(e) => setCommentInput(e.target.value)}
                    placeholder="Conte como foi o acesso, sinalização ou atendimento..."
                    maxLength={2000}
                    required
                  />
                </div>

                {reviewError && (
                  <p className="avaliacao-msg-erro" role="alert">
                    {reviewError}
                  </p>
                )}
                {reviewSuccess && (
                  <p className="avaliacao-msg-sucesso" role="status">
                    {reviewSuccess}
                  </p>
                )}

                <button
                  type="submit"
                  className="avaliacao-enviar-btn"
                  disabled={submittingReview}
                >
                  <Send size={15} aria-hidden="true" />
                  <span>
                    {submittingReview ? "Enviando..." : "Enviar avaliação"}
                  </span>
                </button>
              </form>

              {loadingReviews ? (
                <p className="inst-publica-vazio" role="status">
                  Carregando avaliações...
                </p>
              ) : reviews.length === 0 ? (
                <p className="inst-publica-vazio">
                  Nenhuma avaliação encontrada.
                </p>
              ) : (
                <ul className="avaliacoes-publicas-lista">
                  {reviews.map((rev) => (
                    <li key={rev.id} className="avaliacao-publica-item">
                      <div className="avaliacao-publica-topo">
                        <strong>{rev.authorName}</strong>
                        <span className="avaliacao-publica-data">
                          {formatReviewDate(rev.createdAt)}
                        </span>
                      </div>
                      <div
                        className="avaliacao-publica-estrelas"
                        aria-label={`Nota ${rev.rating} de 5`}
                      >
                        {[1, 2, 3, 4, 5].map((s) => (
                          <Star
                            key={s}
                            size={14}
                            fill={s <= rev.rating ? "currentColor" : "none"}
                            strokeWidth={1.8}
                            aria-hidden="true"
                          />
                        ))}
                        <span>{rev.rating}/5</span>
                      </div>
                      <p>{rev.comment}</p>
                    </li>
                  ))}
                </ul>
              )}
            </article>
          </div>

          <aside
            className="inst-publica-sidebar"
            aria-label="Informações da instituição"
          >
            <div className="inst-publica-box inst-info-card">
              <h2>Informações</h2>

              <div className="info-bloco">
                <h3>Telefone</h3>
                <p>{institution.phone}</p>
              </div>

              <div className="info-bloco">
                <h3>E-mail</h3>
                <p>{institution.email}</p>
              </div>

              <div className="info-bloco">
                <h3>Endereço</h3>
                {addressParts.length > 0 ? (
                  <p>{addressParts.join(", ")}</p>
                ) : (
                  <p className="inst-publica-vazio">
                    Endereço ainda não informado.
                  </p>
                )}
              </div>
            </div>
          </aside>
          </div>
        </div>
      </main>
      {renderFooter()}
      {lightboxImage && (
        <div
          className="recurso-lightbox-backdrop"
          role="dialog"
          aria-modal="true"
          aria-label="Visualização ampliada da foto"
          onClick={() => setLightboxImage(null)}
        >
          <div
            className="recurso-lightbox"
            onClick={(e) => e.stopPropagation()}
          >
            <button
              type="button"
              className="recurso-lightbox-fechar"
              aria-label="Fechar foto ampliada"
              onClick={() => setLightboxImage(null)}
            >
              <X size={20} aria-hidden="true" />
            </button>
            <img src={lightboxImage.imageUrl} alt={lightboxImage.altText} />
            <p className="recurso-lightbox-legenda">{lightboxImage.altText}</p>
          </div>
        </div>
      )}
    </div>
  );
}

export default InstituicaoPublica;
