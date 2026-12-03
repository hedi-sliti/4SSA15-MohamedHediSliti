package tn.esprit.backend.service;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import tn.esprit.backend.entity.Projet;
import tn.esprit.backend.repository.ProjetRepository;
import tn.esprit.backend.service.impl.ProjetServiceImpl;

import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class ProjetServiceImplTest {

    @Mock
    ProjetRepository projetRepository;

    @InjectMocks
    ProjetServiceImpl projetService;

    private Projet projet(Long id, String sujet) {
        Projet p = new Projet();
        p.setId(id);
        p.setSujet(sujet);
        return p;
    }

    @Test
    void addProjet_enregistreLeProjet() {
        Projet p = projet(null, "Pipeline CI/CD");
        when(projetRepository.save(p)).thenReturn(projet(1L, "Pipeline CI/CD"));

        Projet resultat = projetService.addProjet(p);

        assertEquals(1L, resultat.getId());
        verify(projetRepository).save(p);
    }

    @Test
    void updateProjet_enregistreLesModifications() {
        Projet p = projet(1L, "Nouveau sujet");
        when(projetRepository.save(p)).thenReturn(p);

        assertEquals("Nouveau sujet", projetService.updateProjet(p).getSujet());
    }

    @Test
    void getProjetById_retourneNullSiAbsent() {
        when(projetRepository.findById(99L)).thenReturn(Optional.empty());

        assertNull(projetService.getProjetById(99L));
    }

    @Test
    void getProjetById_retourneLeProjet() {
        when(projetRepository.findById(1L)).thenReturn(Optional.of(projet(1L, "DevOps")));

        assertEquals("DevOps", projetService.getProjetById(1L).getSujet());
    }

    @Test
    void getAllProjets_retourneTousLesProjets() {
        when(projetRepository.findAll()).thenReturn(List.of(projet(1L, "A"), projet(2L, "B")));

        assertEquals(2, projetService.getAllProjets().size());
    }

    @Test
    void deleteProjet_supprimeParId() {
        projetService.deleteProjet(5L);

        verify(projetRepository).deleteById(5L);
    }
}
