package com.ifs.menteconecta.repository;

import com.ifs.menteconecta.model.Availability;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Repository
public interface AvailabilityRepository extends JpaRepository<Availability, Long> {
    // Método adicionado de volta para corrigir o erro
    Optional<Availability> findByIdAndIsAvailableTrue(Long id);

    // Para a tela do aluno (só horários vagos e futuros)
    List<Availability> findByProfessionalIdAndIsAvailableTrueAndSlotStartAfter(Long professionalId, LocalDateTime after);

    // Para a tela de gerenciamento do profissional (todos os horários futuros)
    List<Availability> findAllByProfessionalIdAndSlotStartAfter(Long professionalId, LocalDateTime after);

    // Para re-disponibilizar um horário ao cancelar
    Optional<Availability> findByProfessionalIdAndSlotStart(Long professionalId, LocalDateTime slotStart);
}
