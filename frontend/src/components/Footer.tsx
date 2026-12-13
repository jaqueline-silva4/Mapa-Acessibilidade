import { Link } from 'react-router-dom'
import './Footer.css'

const Footer = () => {
  return (
    <footer className="footer" tabIndex={-1} id="rodape">
      <div className="footer-content">
        <div className="footer-brand">
          <Link className="footer-brand-name" to="/" aria-label="Acessa+ - Início">
            <img className="accessibility-icon" src="/favicon.png" alt="" aria-hidden="true" />
            <span>Acessa+</span>
          </Link>

          <p>
            Acessibilidade para todos.
          </p>
        </div>

        <div className="footer-links">
          <h2>Navegação</h2>
          <Link to="/">Início</Link>
          <Link to="/instituicoes">Instituições</Link>
          <Link to="/mapa">Mapa</Link>
          <Link to="/sobre">Sobre</Link>
          <Link to="/faq">FAQ</Link>
          <Link to="/#contato-home">Fale Conosco</Link>
          <Link to="/login">Área Administrativa</Link>
        </div>

        <div className="footer-contact">
          <h2>Mapa da Acessibilidade</h2>
          <p>
            Encontre espaços acessíveis e contribua para uma cidade mais inclusiva.
          </p>
        </div>
      </div>

      <div className="footer-bottom">
        <p>
          © {new Date().getFullYear()} Acessa+. Todos os direitos reservados.
        </p>
      </div>
    </footer>
  )
}

export default Footer
