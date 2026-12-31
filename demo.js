// Os quadros abaixo são os que o próprio Gibi detectou nesta página: [x, y, largura, altura].
{
  const Q = [[0.0406, 0.0288, 0.9189, 0.2525], [0.1376, 0.2925, 0.7249, 0.1737], [0.0406, 0.485, 0.3034, 0.4863], [0.3563, 0.485, 0.2892, 0.4863], [0.6578, 0.485, 0.3016, 0.4863]];
  const $ = i => document.getElementById(i), palco = $('palco'), folha = $('folha'), luz = $('luz');
  let k = 2; // 0 é a página inteira
  const desenha = () => {
    const [x, y, w, h] = k ? Q[k - 1] : [0, 0, 1, 1], W = folha.offsetWidth, H = folha.offsetHeight, vw = palco.clientWidth, vh = palco.clientHeight, m = k ? 18 : 0;
    const s = Math.min((vw - 2 * m) / (w * W), (vh - 2 * m) / (h * H));
    folha.style.transform = `translate(${vw / 2 - (x + w / 2) * W * s}px,${vh / 2 - (y + h / 2) * H * s}px) scale(${s})`;
    Object.assign(luz.style, { left: x * 100 + '%', top: y * 100 + '%', width: w * 100 + '%', height: h * 100 + '%', opacity: k ? 1 : 0 });
    $('onde').textContent = k ? `Quadro ${k} de ${Q.length}` : 'Página inteira';
  };
  const vai = d => { k = (k + d + Q.length + 1) % (Q.length + 1); desenha(); };
  $('ant').onclick = () => vai(-1); $('prox').onclick = () => vai(1);
  palco.onclick = e => vai(e.clientX - palco.getBoundingClientRect().left < palco.clientWidth / 3 ? -1 : 1);
  palco.onkeydown = e => { const d = { ArrowLeft: -1, ArrowRight: 1 }[e.key]; if (d) { e.preventDefault(); vai(d); } };
  const medidor = new ResizeObserver(desenha); medidor.observe(palco);
  desenha();
}
