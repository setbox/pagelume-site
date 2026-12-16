const agente = navigator.userAgent;
const celular = /Android|iPhone|iPad|Mobile/i.test(agente) || (/Mac/.test(agente) && navigator.maxTouchPoints > 1);
const sistema = celular ? null : /Windows/.test(agente) ? "windows" : /Linux|X11/.test(agente) ? "linux" : "mac";
const botao = document.querySelector("#baixar-agora");

if (celular) {
  botao.textContent = "Como baixar no computador";
} else if (sistema !== "mac") {
  document.querySelector("#mac").open = false;
  document.querySelector(`#${sistema}`).open = true;
  botao.textContent = `Baixar para ${sistema === "windows" ? "Windows" : "Linux"}`;
}

const estante = document.querySelector(".estante");
const pontos = [...estante.querySelectorAll(".bolinha:not([data-estado])")];

if (!matchMedia("(prefers-reduced-motion: reduce)").matches) {
  const valores = pontos.map((ponto) => ponto.style.getPropertyValue("--p"));
  pontos.forEach((ponto) => ponto.style.setProperty("--p", 0));
  new IntersectionObserver((entradas, observador) => {
    if (!entradas.some((entrada) => entrada.isIntersecting)) return;
    observador.disconnect();
    pontos.forEach((ponto, i) => setTimeout(() => ponto.style.setProperty("--p", valores[i]), i * 180));
  }, { threshold: 0.2 }).observe(estante);
}

for (const copiar of document.querySelectorAll("[data-copiar]")) {
  if (!navigator.clipboard) break;
  copiar.hidden = false;
  copiar.addEventListener("click", async () => {
    try {
      await navigator.clipboard.writeText(copiar.parentElement.querySelector("code").textContent);
      copiar.textContent = "Copiado";
    } catch {
      copiar.textContent = "Não copiou";
    }
    setTimeout(() => (copiar.textContent = "Copiar"), 2000);
  });
}
