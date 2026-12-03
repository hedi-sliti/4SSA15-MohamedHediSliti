package tn.esprit.backend.service;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import tn.esprit.backend.entity.Projet;
import tn.esprit.backend.entity.ProjetDetaille;
import tn.esprit.backend.repository.ProjetDetailleRepository;
import tn.esprit.backend.repository.ProjetRepository;
import tn.esprit.backend.service.impl.ProjetDetailleServiceImpl;

import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class ProjetDetailleServiceImplTest {

    @Mock
    ProjetDetailleRepository projetDetailleRepository;
    @Mock
    ProjetRepository projetRepository;

    @InjectMocks
    ProjetDetailleServiceImpl projetDetailleService;

    private ProjetDetaille detail(Long id) {
        ProjetDetaille d = new ProjetDetaille();
        d.setId(id);
        d.setDescription("Mise en place CI/CD");
        d.setTechnologie("Jenkins");
        d.setCoutProvisoire(1500.0);
        return d;
    }

    @Test
    void addProjetDetaille_enregistreLeDetail() {
        ProjetDetaille d = detail(null);
        when(projetDetailleRepository.save(d)).thenReturn(detail(1L));

        assertEquals(1L, projetDetailleService.addProjetDetaille(d).getId());
    }

    @Test
    void getProjetDetaillesByProjet_delegueAuRepository() {
        when(projetDetailleRepository.findByProjetId(3L)).thenReturn(List.of(detail(1L)));

        assertEquals(1, projetDetailleService.getProjetDetaillesByProjet(3L).size());
    }

    @Test
    void assignProjetDetailleToProjet_associeLeProjet() {
        ProjetDetaille d = detail(1L);
        Projet p = new Projet();
        p.setId(3L);
        when(projetDetailleRepository.findById(1L)).thenReturn(Optional.of(d));
        when(projetRepository.findById(3L)).thenReturn(Optional.of(p));
        when(projetDetailleRepository.save(any(ProjetDetaille.class))).thenAnswer(inv -> inv.getArgument(0));

        assertEquals(3L, projetDetailleService.assignProjetDetailleToProjet(1L, 3L).getProjet().getId());
    }

    @Test
    void getAllProjetsDetailles_retourneLaListe() {
        when(projetDetailleRepository.findAll()).thenReturn(List.of(detail(1L), detail(2L)));

        assertEquals(2, projetDetailleService.getAllProjetsDetailles().size());
    }

    @Test
    void deleteProjetDetaille_supprimeParId() {
        projetDetailleService.deleteProjetDetaille(2L);

        verify(projetDetailleRepository).deleteById(2L);
    }
}
