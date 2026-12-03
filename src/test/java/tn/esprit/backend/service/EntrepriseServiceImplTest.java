package tn.esprit.backend.service;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import tn.esprit.backend.entity.Entreprise;
import tn.esprit.backend.repository.EntrepriseRepository;
import tn.esprit.backend.service.impl.EntrepriseServiceImpl;

import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class EntrepriseServiceImplTest {

    @Mock
    EntrepriseRepository entrepriseRepository;

    @InjectMocks
    EntrepriseServiceImpl entrepriseService;

    private Entreprise entreprise(Long id, String nom) {
        Entreprise e = new Entreprise();
        e.setId(id);
        e.setNom(nom);
        e.setAdresse("Tunis");
        return e;
    }

    @Test
    void addEntreprise_enregistreLEntreprise() {
        Entreprise e = entreprise(null, "ESPRIT");
        when(entrepriseRepository.save(e)).thenReturn(entreprise(1L, "ESPRIT"));

        assertEquals(1L, entrepriseService.addEntreprise(e).getId());
    }

    @Test
    void updateEntreprise_enregistreLesModifications() {
        Entreprise e = entreprise(1L, "ESPRIT Tech");
        when(entrepriseRepository.save(e)).thenReturn(e);

        assertEquals("ESPRIT Tech", entrepriseService.updateEntreprise(e).getNom());
    }

    @Test
    void getEntrepriseById_retourneNullSiAbsent() {
        when(entrepriseRepository.findById(7L)).thenReturn(Optional.empty());

        assertNull(entrepriseService.getEntrepriseById(7L));
    }

    @Test
    void getAllEntreprises_retourneLaListe() {
        when(entrepriseRepository.findAll()).thenReturn(List.of(entreprise(1L, "A")));

        assertEquals(1, entrepriseService.getAllEntreprises().size());
    }

    @Test
    void deleteEntreprise_supprimeParId() {
        entrepriseService.deleteEntreprise(3L);

        verify(entrepriseRepository).deleteById(3L);
    }
}
