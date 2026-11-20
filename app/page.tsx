"use client";

import { useMemo, useState } from "react";
import { ArrowRight, CalendarDays, CheckCircle2, ChevronDown, Clock3, MapPin, Search, ShieldCheck, Sparkles, Star, Wrench, Zap } from "lucide-react";

const categories = ["Todos", "Limpeza", "Elétrica", "Encanamento", "Montagem", "Beleza", "Aulas"];
const professionals = [
  { name: "Mariana Costa", role: "Limpeza residencial", city: "São Paulo, SP", rating: "4,9", jobs: 128, price: "A partir de R$ 120", initials: "MC", color: "peach" },
  { name: "Rafael Oliveira", role: "Eletricista", city: "Campinas, SP", rating: "5,0", jobs: 86, price: "A partir de R$ 90", initials: "RO", color: "blue" },
  { name: "João Pedro Lima", role: "Montagem de móveis", city: "Goiânia, GO", rating: "4,8", jobs: 74, price: "A partir de R$ 80", initials: "JL", color: "green" }
];

export default function Home() {
  const [mode, setMode] = useState<"client" | "pro">("client");
  const [category, setCategory] = useState("Todos");
  const [city, setCity] = useState("");
  const [query, setQuery] = useState("");
  const [sent, setSent] = useState(false);
  const shown = useMemo(() => professionals.filter(p =>
    (category === "Todos" || p.role.toLowerCase().includes(category.toLowerCase().slice(0, -1)) || p.role.toLowerCase().includes(category.toLowerCase())) &&
    (p.city.toLowerCase().includes(city.toLowerCase()) || !city) &&
    (p.role.toLowerCase().includes(query.toLowerCase()) || p.name.toLowerCase().includes(query.toLowerCase()) || !query)
  ), [category, city, query]);

  return <main>
    <nav className="nav wrap">
      <a className="brand" href="#"><span className="brand-mark">F</span> freela<span>já.</span></a>
      <div className="nav-links"><a href="#como-funciona">Como funciona</a><a href="#categorias">Categorias</a><a href="#profissionais">Profissionais</a></div>
      <div className="nav-actions">
        <button className={mode === "client" ? "mode active" : "mode"} onClick={() => setMode("client")}>Quero contratar</button>
        <button className={mode === "pro" ? "mode active" : "mode"} onClick={() => setMode("pro")}>Sou profissional</button>
      </div>
    </nav>

    <section className="hero">
      <div className="wrap hero-grid">
        <div className="hero-copy">
          <div className="eyebrow"><Sparkles size={15}/> O seu próximo serviço começa aqui</div>
          <h1>Seu serviço.<br/><em>Seu horário.</em><br/>Sua oportunidade.</h1>
          <p>Conectamos quem precisa de um serviço a quem sabe fazer bem feito. Encontre profissionais ou encontre novos clientes.</p>
          <div className="hero-points"><span><CheckCircle2 size={16}/> Agende com antecedência</span><span><ShieldCheck size={16}/> Perfis avaliados</span></div>
          {mode === "client" ? <div className="search-card">
            <label><span>O que você precisa?</span><div><Search size={17}/><input value={query} onChange={e => setQuery(e.target.value)} placeholder="Ex.: eletricista, limpeza..." /></div></label>
            <label><span>Onde?</span><div><MapPin size={17}/><input value={city} onChange={e => setCity(e.target.value)} placeholder="Sua cidade" /></div></label>
            <button className="search-btn" onClick={() => document.getElementById("profissionais")?.scrollIntoView({ behavior: "smooth" })}>Buscar <ArrowRight size={17}/></button>
          </div> : <div className="pro-callout"><strong>Transforme seu talento em oportunidade.</strong><span>Mostre seu trabalho, organize sua agenda e conquiste clientes.</span><button className="search-btn" onClick={() => document.getElementById("cadastro-pro")?.scrollIntoView({ behavior: "smooth" })}>Quero me cadastrar <ArrowRight size={17}/></button></div>}
        </div>
        <div className="hero-art">
          <div className="art-orbit orbit-one"></div><div className="art-orbit orbit-two"></div>
          <div className="art-card main-art"><div className="art-top"><span className="live-dot"></span> PROFISSIONAIS PERTO DE VOCÊ</div><div className="art-avatar">👩🏽‍🔧</div><div className="art-name">Talento que resolve.</div><div className="art-sub">Do primeiro contato à conclusão do serviço.</div><div className="art-rating"><Star size={14} fill="currentColor"/> 4,9 <span>• milhares de possibilidades</span></div></div>
          <div className="float-card float-date"><CalendarDays size={18}/><div><b>Na sua agenda</b><small>Você escolhe o horário</small></div></div>
          <div className="float-card float-check"><CheckCircle2 size={18}/><div><b>Combinado!</b><small>Solicitação enviada</small></div></div>
          <div className="hero-spark">✳</div>
        </div>
      </div>
    </section>

    <section className="trust wrap"><div><ShieldCheck/><b>Mais confiança</b><span>Perfis e avaliações</span></div><div><CalendarDays/><b>Mais organização</b><span>Agendamento antecipado</span></div><div><Clock3/><b>Mais liberdade</b><span>Você escolhe quando</span></div><div><Zap/><b>Mais oportunidades</b><span>Conexões em todo o Brasil</span></div></section>

    <section className="section wrap" id="categorias"><div className="section-head"><div><div className="eyebrow">ENCONTRE O QUE PRECISA</div><h2>Qual serviço você procura?</h2></div><span className="muted">Uma plataforma. Muitas soluções.</span></div><div className="chips">{categories.map(c => <button key={c} className={category === c ? "chip selected" : "chip"} onClick={() => setCategory(c)}>{c}</button>)}</div></section>

    <section className="section professionals" id="profissionais"><div className="wrap"><div className="section-head"><div><div className="eyebrow">GENTE QUE FAZ ACONTECER</div><h2>Profissionais em destaque</h2></div><span className="muted">Perfis ilustrativos para demonstração</span></div><div className="pro-grid">{shown.length ? shown.map(p => <article className="pro-card" key={p.name}><div className={"pro-avatar " + p.color}>{p.initials}</div><div className="pro-info"><h3>{p.name}</h3><p>{p.role}</p><div className="pro-meta"><span><Star size={14} fill="currentColor"/> {p.rating} ({p.jobs} serviços)</span><span><MapPin size={14}/> {p.city}</span></div><div className="pro-bottom"><b>{p.price}</b><button onClick={() => alert("Em breve: solicitação de agendamento.")}>Ver perfil <ArrowRight size={15}/></button></div></div></article>) : <div className="empty">Nenhum perfil demonstrativo encontrado. Tente outra busca.</div>}</div></div></section>

    <section className="how wrap" id="como-funciona"><div className="how-copy"><div className="eyebrow">SIMPLES ASSIM</div><h2>Do pedido ao serviço, sem complicação.</h2><p>Você combina tudo com clareza e escolhe o melhor momento para realizar o serviço.</p><a className="text-link" href="#profissionais">Encontrar profissionais <ArrowRight size={16}/></a></div><div className="steps"><div className="step"><span>01</span><div><b>Encontre</b><p>Busque por serviço e região.</p></div></div><div className="step"><span>02</span><div><b>Combine</b><p>Confira o perfil, preço e disponibilidade.</p></div></div><div className="step"><span>03</span><div><b>Agende</b><p>Escolha a data e o horário com o profissional.</p></div></div></div></section>

    <section className="join" id="cadastro-pro"><div className="wrap join-inner"><div><div className="eyebrow">VOCÊ É PROFISSIONAL?</div><h2>Seu talento merece<br/>ser encontrado.</h2><p>Cadastre seu interesse e seja um dos primeiros a conhecer a plataforma.</p></div><form onSubmit={e => { e.preventDefault(); setSent(true); }}><label>Seu nome<input required placeholder="Como podemos te chamar?" /></label><label>Seu e-mail<input type="email" required placeholder="voce@email.com" /></label><label>Qual serviço você oferece?<input required placeholder="Ex.: eletricista, manicure..." /></label><button className="search-btn" type="submit">{sent ? "Interesse registrado (demonstração)" : "Quero fazer parte"} <ArrowRight size={17}/></button><small>Protótipo: os dados não são enviados nem armazenados.</small></form></div></section>

    <footer className="footer wrap"><a className="brand" href="#"><span className="brand-mark">F</span> freela<span>já.</span></a><span>Seu serviço. Seu horário. Sua oportunidade.</span><span>© 2026 Freela Já · Protótipo</span></footer>
  </main>;
}
