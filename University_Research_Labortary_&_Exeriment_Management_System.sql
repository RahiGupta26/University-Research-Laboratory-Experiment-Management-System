
-- UNIVERSITY RESEARCH LABORATORY & EXPERIMENT MANAGEMENT SYSTEM
-- Student: Rahi Gupta | Roll No: 2510992939 | Section: G-8

DROP DATABASE IF EXISTS university_research_lab;
CREATE DATABASE university_research_lab
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;
USE university_research_lab;

-- 1. RESEARCH_PERSONNEL (Supertype: Total, Disjoint Specialization)
CREATE TABLE RESEARCH_PERSONNEL (
    PersonnelID INT AUTO_INCREMENT PRIMARY KEY,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    Email VARCHAR(120) NOT NULL UNIQUE,
    DateOfBirth DATE NOT NULL,
    JoiningDate DATE NOT NULL,
    PersonnelType ENUM('Researcher', 'Supervisor', 'Assistant') NOT NULL,
    Status ENUM('Active', 'On_Leave', 'Inactive') NOT NULL DEFAULT 'Active',
    CONSTRAINT chk_personnel_dates CHECK (JoiningDate >= DateOfBirth)
);

-- 2. PERSONNEL_PHONE (1NF Multivalued Attribute)
CREATE TABLE PERSONNEL_PHONE (
    PersonnelID INT NOT NULL,
    Phone VARCHAR(20) NOT NULL,
    PRIMARY KEY (PersonnelID, Phone),
    CONSTRAINT fk_phone_personnel FOREIGN KEY (PersonnelID)
        REFERENCES RESEARCH_PERSONNEL(PersonnelID) ON UPDATE CASCADE ON DELETE CASCADE
);

-- 3. LABORATORY
CREATE TABLE LABORATORY (
    LabID INT AUTO_INCREMENT PRIMARY KEY,
    LabName VARCHAR(100) NOT NULL UNIQUE,
    Building VARCHAR(100) NOT NULL,
    RoomNumber VARCHAR(30) NOT NULL,
    LabType ENUM('Biochemistry', 'Molecular Biology', 'Organic Chemistry',
                 'Nanotechnology', 'Analytical', 'Physics') NOT NULL,
    Capacity INT NOT NULL,
    SafetyRating ENUM('BSL-1', 'BSL-2', 'BSL-3', 'BSL-4') NOT NULL DEFAULT 'BSL-2',
    OperationalStatus ENUM('Operational', 'Under_Maintenance', 'Closed') NOT NULL DEFAULT 'Operational',
    CONSTRAINT chk_lab_capacity CHECK (Capacity > 0)
);

-- 4. RESEARCHER (Subtype)
CREATE TABLE RESEARCHER (
    ResearcherID INT PRIMARY KEY,
    ResearchField VARCHAR(100) NOT NULL,
    PrimaryLabID INT NULL,
    CONSTRAINT fk_researcher_personnel FOREIGN KEY (ResearcherID)
        REFERENCES RESEARCH_PERSONNEL(PersonnelID) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_researcher_lab FOREIGN KEY (PrimaryLabID)
        REFERENCES LABORATORY(LabID) ON UPDATE CASCADE ON DELETE SET NULL
);

-- 5. RESEARCHER_SPECIALIZATION (1NF Multivalued Attribute)
CREATE TABLE RESEARCHER_SPECIALIZATION (
    ResearcherID INT NOT NULL,
    SpecializationArea VARCHAR(100) NOT NULL,
    PRIMARY KEY (ResearcherID, SpecializationArea),
    CONSTRAINT fk_spec_researcher FOREIGN KEY (ResearcherID)
        REFERENCES RESEARCHER(ResearcherID) ON UPDATE CASCADE ON DELETE CASCADE
);

-- 6. SUPERVISOR (Subtype)
CREATE TABLE SUPERVISOR (
    SupervisorID INT PRIMARY KEY,
    Department VARCHAR(100) NOT NULL,
    Specialization VARCHAR(150) NOT NULL,
    MaxProjectsAllowed INT NOT NULL DEFAULT 5,
    CONSTRAINT chk_max_projects CHECK (MaxProjectsAllowed > 0),
    CONSTRAINT fk_supervisor_personnel FOREIGN KEY (SupervisorID)
        REFERENCES RESEARCH_PERSONNEL(PersonnelID) ON UPDATE CASCADE ON DELETE CASCADE
);

-- 7. RESEARCH_PROJECT
CREATE TABLE RESEARCH_PROJECT (
    ProjectID INT AUTO_INCREMENT PRIMARY KEY,
    ProjectTitle VARCHAR(200) NOT NULL UNIQUE,
    Description TEXT,
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    Status ENUM('Proposed', 'Active', 'Completed', 'Suspended', 'Cancelled') NOT NULL DEFAULT 'Proposed',
    ProjectType ENUM('Basic', 'Applied', 'Clinical', 'Experimental') NOT NULL,
    LabID INT NOT NULL,
    SupervisorID INT NOT NULL,
    SupervisionStartDate DATE NOT NULL,
    CONSTRAINT chk_project_timeline CHECK (EndDate >= StartDate),
    CONSTRAINT fk_project_lab FOREIGN KEY (LabID)
        REFERENCES LABORATORY(LabID) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_project_supervisor FOREIGN KEY (SupervisorID)
        REFERENCES SUPERVISOR(SupervisorID) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- 8. RESEARCH_ASSISTANT (Subtype)
CREATE TABLE RESEARCH_ASSISTANT (
    AssistantID INT PRIMARY KEY,
    EnrollmentNumber VARCHAR(30) NOT NULL UNIQUE,
    Programme ENUM('MSc', 'MTech', 'PhD', 'PostDoc') NOT NULL,
    SkillLevel ENUM('Beginner', 'Intermediate', 'Advanced') NOT NULL,
    StipendAmount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    ProjectID INT NOT NULL,
    AssignedDate DATE NOT NULL,
    TaskRole VARCHAR(100) NOT NULL,
    CONSTRAINT chk_stipend CHECK (StipendAmount >= 0),
    CONSTRAINT fk_assistant_personnel FOREIGN KEY (AssistantID)
        REFERENCES RESEARCH_PERSONNEL(PersonnelID) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_assistant_project FOREIGN KEY (ProjectID)
        REFERENCES RESEARCH_PROJECT(ProjectID) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- 9. PROJECT_ASSIGNMENT (Associative Entity: RESEARCHER M:N RESEARCH_PROJECT)
CREATE TABLE PROJECT_ASSIGNMENT (
    AssignmentID INT AUTO_INCREMENT PRIMARY KEY,
    ResearcherID INT NOT NULL,
    ProjectID INT NOT NULL,
    RoleInProject ENUM('Principal Investigator', 'Co-Investigator', 'Postdoctoral Fellow', 'Research Scholar') NOT NULL,
    AssignmentStartDate DATE NOT NULL,
    AssignmentEndDate DATE,
    HoursPerWeek INT NOT NULL DEFAULT 20,
    CONSTRAINT uq_researcher_project UNIQUE (ResearcherID, ProjectID, AssignmentStartDate),
    CONSTRAINT chk_hours_per_week CHECK (HoursPerWeek BETWEEN 1 AND 60),
    CONSTRAINT chk_assignment_dates CHECK (AssignmentEndDate IS NULL OR AssignmentEndDate >= AssignmentStartDate),
    CONSTRAINT fk_assign_researcher FOREIGN KEY (ResearcherID)
        REFERENCES RESEARCHER(ResearcherID) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_assign_project FOREIGN KEY (ProjectID)
        REFERENCES RESEARCH_PROJECT(ProjectID) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- 10. EXPERIMENT
CREATE TABLE EXPERIMENT (
    ExperimentID INT AUTO_INCREMENT PRIMARY KEY,
    ExperimentName VARCHAR(150) NOT NULL,
    Objective TEXT NOT NULL,
    PlannedDate DATE NOT NULL,
    ExecutionDate DATE,
    StartTime TIME,
    EndTime TIME,
    Status ENUM('Planned', 'Scheduled', 'Running', 'Completed', 'Failed', 'Cancelled') NOT NULL DEFAULT 'Planned',
    ProtocolReference VARCHAR(100) NOT NULL,
    ProjectID INT NOT NULL,
    LeadResearcherID INT NOT NULL,
    LabID INT NOT NULL,
    BenchNumber VARCHAR(20),
    EnvironmentalConditions VARCHAR(150),
    CONSTRAINT chk_exp_time CHECK (EndTime IS NULL OR StartTime IS NULL OR EndTime >= StartTime),
    CONSTRAINT fk_exp_project FOREIGN KEY (ProjectID)
        REFERENCES RESEARCH_PROJECT(ProjectID) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_exp_researcher FOREIGN KEY (LeadResearcherID)
        REFERENCES RESEARCHER(ResearcherID) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_exp_lab FOREIGN KEY (LabID)
        REFERENCES LABORATORY(LabID) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- 11. EQUIPMENT
CREATE TABLE EQUIPMENT (
    EquipmentID INT AUTO_INCREMENT PRIMARY KEY,
    EquipmentName VARCHAR(120) NOT NULL,
    EquipmentType VARCHAR(80) NOT NULL,
    SerialNumber VARCHAR(80) NOT NULL UNIQUE,
    PurchaseDate DATE NOT NULL,
    WarrantyExpiry DATE,
    LastMaintenanceDate DATE,
    NextMaintenanceDue DATE,
    AvailabilityStatus ENUM('Available', 'In_Use', 'Under_Maintenance', 'Retired') NOT NULL DEFAULT 'Available',
    LabID INT NOT NULL,
    InstallationDate DATE NOT NULL,
    RoomSection VARCHAR(50),
    CONSTRAINT fk_equipment_lab FOREIGN KEY (LabID)
        REFERENCES LABORATORY(LabID) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- 12. EQUIPMENT_ALLOCATION (Associative Entity: EXPERIMENT M:N EQUIPMENT)
CREATE TABLE EQUIPMENT_ALLOCATION (
    AllocationID INT AUTO_INCREMENT PRIMARY KEY,
    ExperimentID INT NOT NULL,
    EquipmentID INT NOT NULL,
    AllocationStart DATETIME NOT NULL,
    AllocationEnd DATETIME NOT NULL,
    UsagePurpose VARCHAR(150) NOT NULL,
    AllocationStatus ENUM('Reserved', 'In_Progress', 'Completed', 'Cancelled') NOT NULL DEFAULT 'Reserved',
    CONSTRAINT chk_allocation_window CHECK (AllocationEnd > AllocationStart),
    CONSTRAINT fk_alloc_experiment FOREIGN KEY (ExperimentID)
        REFERENCES EXPERIMENT(ExperimentID) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_alloc_equipment FOREIGN KEY (EquipmentID)
        REFERENCES EQUIPMENT(EquipmentID) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- 13. SAMPLE
CREATE TABLE SAMPLE (
    SampleID INT AUTO_INCREMENT PRIMARY KEY,
    SampleName VARCHAR(120) NOT NULL,
    SampleType ENUM('Biological', 'Chemical', 'Tissue', 'DNA/RNA', 'Bacterial Culture', 'Soil/Geological') NOT NULL,
    Description TEXT,
    CollectionDate DATE NOT NULL,
    ExpiryDate DATE,
    QuantityAvailable DECIMAL(10,3) NOT NULL DEFAULT 0.000,
    Unit VARCHAR(20) NOT NULL,
    StorageConditions VARCHAR(150) NOT NULL,
    Status ENUM('Available', 'Reserved', 'In_Use', 'Consumed', 'Expired', 'Disposed') NOT NULL DEFAULT 'Available',
    LabID INT NOT NULL,
    StorageLocationDetail VARCHAR(150) NOT NULL,
    StorageDate DATE NOT NULL,
    CONSTRAINT chk_sample_qty CHECK (QuantityAvailable >= 0),
    CONSTRAINT fk_sample_lab FOREIGN KEY (LabID)
        REFERENCES LABORATORY(LabID) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- 14. SAMPLE_USAGE (Associative Entity: EXPERIMENT M:N SAMPLE)
CREATE TABLE SAMPLE_USAGE (
    UsageID INT AUTO_INCREMENT PRIMARY KEY,
    ExperimentID INT NOT NULL,
    SampleID INT NOT NULL,
    QuantityUsed DECIMAL(10,3) NOT NULL,
    Unit VARCHAR(20) NOT NULL,
    UsageDate DATE NOT NULL,
    DisposalMethod VARCHAR(100),
    CONSTRAINT chk_sample_used_positive CHECK (QuantityUsed > 0),
    CONSTRAINT fk_smp_usage_exp FOREIGN KEY (ExperimentID)
        REFERENCES EXPERIMENT(ExperimentID) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_smp_usage_smp FOREIGN KEY (SampleID)
        REFERENCES SAMPLE(SampleID) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- 15. CHEMICAL_MATERIAL
CREATE TABLE CHEMICAL_MATERIAL (
    MaterialID INT AUTO_INCREMENT PRIMARY KEY,
    MaterialName VARCHAR(120) NOT NULL,
    CASNumber VARCHAR(30) NOT NULL UNIQUE,
    ChemicalFormula VARCHAR(80),
    HazardClass ENUM('Non-Hazardous', 'Flammable', 'Corrosive', 'Toxic', 'Oxidizing', 'Biohazard') NOT NULL DEFAULT 'Non-Hazardous',
    AvailableQuantity DECIMAL(10,3) NOT NULL DEFAULT 0.000,
    Unit VARCHAR(20) NOT NULL,
    StorageRequirement VARCHAR(150) NOT NULL,
    ExpiryDate DATE,
    Status ENUM('In_Stock', 'Low_Stock', 'Expired', 'Depleted') NOT NULL DEFAULT 'In_Stock',
    CONSTRAINT chk_material_qty CHECK (AvailableQuantity >= 0)
);

-- 16. MATERIAL_USAGE (Associative Entity: EXPERIMENT M:N CHEMICAL_MATERIAL)
CREATE TABLE MATERIAL_USAGE (
    UsageID INT AUTO_INCREMENT PRIMARY KEY,
    ExperimentID INT NOT NULL,
    MaterialID INT NOT NULL,
    QuantityUsed DECIMAL(10,3) NOT NULL,
    Unit VARCHAR(20) NOT NULL,
    UsageDate DATE NOT NULL,
    SafetyPrecautionVerified BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT chk_mat_used_positive CHECK (QuantityUsed > 0),
    CONSTRAINT fk_mat_usage_exp FOREIGN KEY (ExperimentID)
        REFERENCES EXPERIMENT(ExperimentID) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_mat_usage_mat FOREIGN KEY (MaterialID)
        REFERENCES CHEMICAL_MATERIAL(MaterialID) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- 17. EXPERIMENT_RESULT (Weak Entity identified by EXPERIMENT)
CREATE TABLE EXPERIMENT_RESULT (
    ExperimentID INT NOT NULL,
    ResultNumber INT NOT NULL,
    ResultType ENUM('Quantitative', 'Qualitative', 'Spectral', 'Microscopic', 'Chromatographic') NOT NULL,
    RecordedDate DATE NOT NULL,
    ValueObservation TEXT NOT NULL,
    Unit VARCHAR(30),
    Summary TEXT,
    ValidityStatus ENUM('Preliminary', 'Validated', 'Anomalous', 'Rejected') NOT NULL DEFAULT 'Preliminary',
    Remarks TEXT,
    PRIMARY KEY (ExperimentID, ResultNumber),
    CONSTRAINT chk_result_num CHECK (ResultNumber >= 1),
    CONSTRAINT fk_result_experiment FOREIGN KEY (ExperimentID)
        REFERENCES EXPERIMENT(ExperimentID) ON UPDATE CASCADE ON DELETE CASCADE
);

-- 18. FUNDING
CREATE TABLE FUNDING (
    FundingID INT AUTO_INCREMENT PRIMARY KEY,
    FundingSource ENUM('Government Agency', 'Industry Sponsor', 'University Endowment', 'International Foundation') NOT NULL,
    AgencyName VARCHAR(150) NOT NULL,
    GrantNumber VARCHAR(80) NOT NULL UNIQUE,
    TotalGrantAmount DECIMAL(14,2) NOT NULL,
    Currency VARCHAR(10) NOT NULL DEFAULT 'INR',
    AwardDate DATE NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    Status ENUM('Proposed', 'Approved', 'Active', 'Closed', 'Cancelled') NOT NULL DEFAULT 'Approved',
    CONSTRAINT chk_grant_amount CHECK (TotalGrantAmount > 0),
    CONSTRAINT chk_funding_period CHECK (EndDate >= StartDate)
);

-- 19. PROJECT_FUNDING (Associative Entity: FUNDING M:N RESEARCH_PROJECT)
CREATE TABLE PROJECT_FUNDING (
    AllocationID INT AUTO_INCREMENT PRIMARY KEY,
    ProjectID INT NOT NULL,
    FundingID INT NOT NULL,
    AllocatedAmount DECIMAL(14,2) NOT NULL,
    DisbursementDate DATE NOT NULL,
    FundingPurpose VARCHAR(150) NOT NULL,
    CONSTRAINT chk_allocated_amount CHECK (AllocatedAmount > 0),
    CONSTRAINT fk_proj_funding_proj FOREIGN KEY (ProjectID)
        REFERENCES RESEARCH_PROJECT(ProjectID) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_proj_funding_fnd FOREIGN KEY (FundingID)
        REFERENCES FUNDING(FundingID) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- 20. RESEARCH_PUBLICATION
CREATE TABLE RESEARCH_PUBLICATION (
    PublicationID INT AUTO_INCREMENT PRIMARY KEY,
    Title VARCHAR(255) NOT NULL UNIQUE,
    PublicationType ENUM('Journal Article', 'Conference Paper', 'Book Chapter', 'Review Paper', 'Patent') NOT NULL,
    JournalOrConference VARCHAR(150) NOT NULL,
    PublicationDate DATE,
    DOI VARCHAR(100) UNIQUE,
    Status ENUM('Draft', 'Submitted', 'Under_Review', 'Accepted', 'Published', 'Withdrawn') NOT NULL DEFAULT 'Draft',
    ProjectID INT NOT NULL,
    CitationAcknowledgment TEXT,
    CONSTRAINT fk_pub_project FOREIGN KEY (ProjectID)
        REFERENCES RESEARCH_PROJECT(ProjectID) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- 21. PUBLICATION_AUTHORSHIP (Associative Entity: RESEARCHER M:N RESEARCH_PUBLICATION)
CREATE TABLE PUBLICATION_AUTHORSHIP (
    AuthorshipID INT AUTO_INCREMENT PRIMARY KEY,
    ResearcherID INT NOT NULL,
    PublicationID INT NOT NULL,
    AuthorOrder INT NOT NULL,
    AuthorRole ENUM('Lead Author', 'Corresponding Author', 'Co-Author', 'Contributing Author') NOT NULL,
    IsCorrespondingAuthor BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT uq_pub_order UNIQUE (PublicationID, AuthorOrder),
    CONSTRAINT uq_researcher_pub UNIQUE (ResearcherID, PublicationID),
    CONSTRAINT chk_author_order CHECK (AuthorOrder >= 1),
    CONSTRAINT fk_authorship_researcher FOREIGN KEY (ResearcherID)
        REFERENCES RESEARCHER(ResearcherID) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_authorship_pub FOREIGN KEY (PublicationID)
        REFERENCES RESEARCH_PUBLICATION(PublicationID) ON UPDATE CASCADE ON DELETE CASCADE
);

-- 22. ASSISTANT_ALLOCATION (Associative Entity: RESEARCH_ASSISTANT M:N EXPERIMENT)
CREATE TABLE ASSISTANT_ALLOCATION (
    AllocationID INT AUTO_INCREMENT PRIMARY KEY,
    AssistantID INT NOT NULL,
    ExperimentID INT NOT NULL,
    AssignedDate DATE NOT NULL,
    TaskRole VARCHAR(100) NOT NULL,
    HoursLogged DECIMAL(5,2) NOT NULL DEFAULT 0.00,
    CONSTRAINT chk_hours_logged CHECK (HoursLogged >= 0.00),
    CONSTRAINT fk_ast_alloc_assistant FOREIGN KEY (AssistantID)
        REFERENCES RESEARCH_ASSISTANT(AssistantID) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_ast_alloc_experiment FOREIGN KEY (ExperimentID)
        REFERENCES EXPERIMENT(ExperimentID) ON UPDATE CASCADE ON DELETE CASCADE
);


-- 1. Insert RESEARCH_PERSONNEL
INSERT INTO RESEARCH_PERSONNEL (FirstName, LastName, Email, DateOfBirth, JoiningDate, PersonnelType, Status) VALUES
('Ramesh', 'Sharma', 'r.sharma@univlab.edu', '1982-04-15', '2015-08-01', 'Researcher', 'Active'),
('Priya', 'Patel', 'p.patel@univlab.edu', '1987-11-20', '2018-01-15', 'Researcher', 'Active'),
('Vikram', 'Seth', 'v.seth@univlab.edu', '1990-06-10', '2020-07-01', 'Researcher', 'Active'),
('Alok', 'Verma', 'a.verma@univlab.edu', '1970-03-22', '2005-09-01', 'Supervisor', 'Active'),
('Sunita', 'Rao', 's.rao@univlab.edu', '1975-09-14', '2010-02-10', 'Supervisor', 'Active'),
('Ananya', 'Sen', 'a.sen@univlab.edu', '1998-12-05', '2023-08-15', 'Assistant', 'Active'),
('Rahul', 'Nair', 'r.nair@univlab.edu', '1999-05-18', '2024-01-10', 'Assistant', 'Active');

-- 2. Insert Multivalued PERSONNEL_PHONE
INSERT INTO PERSONNEL_PHONE VALUES
(1, '+91-9876543210'), (1, '+91-9876543211'),
(2, '+91-9876543212'), (3, '+91-9876543213'),
(4, '+91-9876543214'), (5, '+91-9876543215'),
(6, '+91-9876543216'), (7, '+91-9876543217');

-- 3. Insert LABORATORY Facilities
INSERT INTO LABORATORY (LabName, Building, RoomNumber, LabType, Capacity, SafetyRating, OperationalStatus) VALUES
('Bio-Nanotechnology Lab', 'Science Block A', 'A-301', 'Nanotechnology', 15, 'BSL-2', 'Operational'),
('Advanced Molecular Lab', 'Bio Block C', 'C-104', 'Molecular Biology', 20, 'BSL-3', 'Operational'),
('Analytical Spectroscopy Lab', 'Central Research Wing', 'CRW-210', 'Analytical', 10, 'BSL-1', 'Operational'),
('Synthetic Organic Chemistry Lab', 'Chemistry Annex', 'CH-502', 'Organic Chemistry', 12, 'BSL-2', 'Operational');

-- 4. Insert RESEARCHER Subtypes
INSERT INTO RESEARCHER (ResearcherID, ResearchField, PrimaryLabID) VALUES
(1, 'Nanomedicine & Oncology', 1),
(2, 'Gene Editing & CRISPR Tech', 2),
(3, 'Quantum Sensing Materials', 3);

-- 5. Insert RESEARCHER_SPECIALIZATION
INSERT INTO RESEARCHER_SPECIALIZATION VALUES
(1, 'Targeted Drug Delivery'), (1, 'Lipid Nanoparticles'),
(2, 'CRISPR-Cas9 Cleavage Assays'), (3, 'Optical Emission Spectroscopy');

-- 6. Insert SUPERVISOR Subtypes
INSERT INTO SUPERVISOR (SupervisorID, Department, Specialization, MaxProjectsAllowed) VALUES
(4, 'Department of Biotechnology', 'Molecular Oncology & Genomics', 5),
(5, 'Department of Chemical Sciences', 'Nanomaterials & Polymer Chemistry', 4);

-- 7. Insert RESEARCH_PROJECT
INSERT INTO RESEARCH_PROJECT (ProjectTitle, Description, StartDate, EndDate, Status, ProjectType, LabID, SupervisorID, SupervisionStartDate) VALUES
('Cancer Gene Editing & Cellular Targeting', 'Investigating CRISPR mechanisms for oncogenic mutations', '2026-01-01', '2028-12-31', 'Active', 'Applied', 2, 4, '2026-01-01'),
('Targeted Polymeric Drug Delivery Systems', 'Developing biodegradable polymers for therapeutic transport', '2026-03-01', '2027-08-31', 'Active', 'Experimental', 1, 5, '2026-03-01'),
('Quantum Sensing Matrix for Trace Detection', 'Fabricating semiconductor quantum dots for biomarker detection', '2026-06-01', '2028-05-31', 'Proposed', 'Basic', 3, 4, '2026-06-01'),
('Heavy Metal Phytoremediation Biocatalysis', 'Biochemical remediation using plant enzyme conjugates', '2026-08-01', '2027-12-31', 'Active', 'Experimental', 4, 5, '2026-08-01');

-- 8. Insert RESEARCH_ASSISTANT Subtypes
INSERT INTO RESEARCH_ASSISTANT (AssistantID, EnrollmentNumber, Programme, SkillLevel, StipendAmount, ProjectID, AssignedDate, TaskRole) VALUES
(6, 'ENR-2023-BT-042', 'PhD', 'Advanced', 35000.00, 1, '2026-01-10', 'Cell Culture & Electrophoresis Lead'),
(7, 'ENR-2024-MS-118', 'MSc', 'Intermediate', 18000.00, 2, '2026-03-15', 'Nanoparticle Synthesis Assistant');

-- 9. Insert PROJECT_ASSIGNMENT (M:N)
INSERT INTO PROJECT_ASSIGNMENT (ResearcherID, ProjectID, RoleInProject, AssignmentStartDate, HoursPerWeek) VALUES
(1, 1, 'Co-Investigator', '2026-01-15', 25),
(1, 2, 'Principal Investigator', '2026-03-01', 30),
(2, 1, 'Principal Investigator', '2026-01-01', 35),
(3, 3, 'Principal Investigator', '2026-06-01', 20),
(2, 4, 'Co-Investigator', '2026-08-01', 15);

-- 10. Insert EXPERIMENT Trials
INSERT INTO EXPERIMENT (ExperimentName, Objective, PlannedDate, ExecutionDate, StartTime, EndTime, Status, ProtocolReference, ProjectID, LeadResearcherID, LabID, BenchNumber) VALUES
('CRISPR Cas-9 Gene Cleavage', 'Evaluate endonuclease cutting efficacy on targeted plasmid DNA', '2026-10-02', '2026-10-02', '09:00:00', '15:30:00', 'Completed', 'SOP-MOL-CRISPR-04', 1, 2, 2, 'Bench-B1'),
('Polymer Nanoparticle Assay', 'Measure hydrodynamic radius and stability of drug-loaded micelles', '2026-10-05', '2026-10-05', '10:00:00', '17:00:00', 'Completed', 'SOP-NANO-DLS-08', 2, 1, 1, 'Bench-A4'),
('Kinase Inhibitor Synthesis', 'Reagent coupling assay under controlled thermal reflux', '2026-10-08', '2026-10-08', '08:30:00', '16:00:00', 'Running', 'SOP-ORG-SYN-12', 1, 2, 4, 'Bench-C2'),
('Quantum Dot Spectroscopy', 'Characterize photoluminescence emission spectra of CdSe dots', '2026-10-12', NULL, NULL, NULL, 'Scheduled', 'SOP-SPEC-PL-02', 3, 3, 3, 'Bench-D1'),
('Thermal Protein Denaturation', 'Assess stability shift across varying buffer pH', '2026-10-15', '2026-10-15', '11:00:00', '14:30:00', 'Completed', 'SOP-BIO-TPD-01', 2, 1, 2, 'Bench-B3'),
('Heavy Metal Phytoremediation', 'Enzyme degradation kinetics in spiked water samples', '2026-10-18', NULL, NULL, NULL, 'Planned', 'SOP-BIO-PHYTO-05', 4, 1, 4, 'Bench-C5');

-- 11. Insert EQUIPMENT Assets
INSERT INTO EQUIPMENT (EquipmentName, EquipmentType, SerialNumber, PurchaseDate, AvailabilityStatus, LabID, InstallationDate, RoomSection) VALUES
('Confocal Laser Microscope', 'Fluorescence Imaging', 'EQ-CLM-9021', '2021-04-10', 'Available', 2, '2021-05-01', 'Optics Bay 1'),
('Dynamic Light Scattering Unit', 'Nanoparticle Analyzer', 'EQ-DLS-4011', '2022-09-15', 'Available', 1, '2022-10-01', 'Analysis Bay 2'),
('High-Performance Liquid Chromatograph', 'Chromatography', 'EQ-HPL-3004', '2020-01-20', 'In_Use', 4, '2020-02-15', 'Chromatography Core'),
('UV-Vis Fluorometer Spectrometer', 'Optical Emission', 'EQ-UVS-7102', '2023-11-05', 'Available', 3, '2023-11-20', 'Spectroscopy Suite'),
('Thermal Cycler PCR Station', 'DNA Amplification', 'EQ-PCR-5520', '2022-03-12', 'Available', 2, '2022-03-25', 'Clean Room 2');

-- 12. Insert EQUIPMENT_ALLOCATION (M:N)
INSERT INTO EQUIPMENT_ALLOCATION (ExperimentID, EquipmentID, AllocationStart, AllocationEnd, UsagePurpose, AllocationStatus) VALUES
(1, 1, '2026-10-02 09:00:00', '2026-10-02 14:00:00', 'Confocal Cleavage Verification', 'Completed'),
(2, 2, '2026-10-05 10:00:00', '2026-10-05 16:30:00', 'Micelle Size Profiling', 'Completed'),
(3, 3, '2026-10-08 08:30:00', '2026-10-08 17:00:00', 'Compound Purification', 'In_Progress'),
(4, 4, '2026-10-12 09:30:00', '2026-10-12 13:00:00', 'Photoluminescence Measurement', 'Reserved'),
(5, 5, '2026-10-15 11:00:00', '2026-10-15 14:30:00', 'Melting Curve Thermal Ramp', 'Completed');

-- 13. Insert SAMPLE Specimens
INSERT INTO SAMPLE (SampleName, SampleType, CollectionDate, QuantityAvailable, Unit, StorageConditions, Status, LabID, StorageLocationDetail, StorageDate) VALUES
('Plasmid pX458 DNA', 'DNA/RNA', '2026-09-10', 450.000, 'uL', '-20°C Cryo-Freezer', 'Available', 2, 'Freezer-A, Shelf 1', '2026-09-10'),
('PLGA-PEG Copolymer Aliquot', 'Chemical', '2026-09-18', 25.500, 'g', 'Desiccator Cabinet', 'Available', 1, 'Cabinet-3, Bin 12', '2026-09-18'),
('MCF-7 Breast Cancer Lysate', 'Tissue', '2026-09-22', 180.000, 'uL', '-80°C Ultra-Low Freezer', 'Available', 2, 'Freezer-C, Box 4', '2026-09-22'),
('CdSe Core Semiconductor Dots', 'Chemical', '2026-09-28', 10.000, 'mL', 'Inert Nitrogen Glovebox', 'Available', 3, 'Glovebox-1, Slot 6', '2026-09-28'),
('Spiked Lead Contaminated Soil Extract', 'Soil/Geological', '2026-10-01', 500.000, 'mL', '4°C Cold Room', 'Available', 4, 'ColdRoom-2, Rack 5', '2026-10-01');

-- 14. Insert SAMPLE_USAGE (M:N)
INSERT INTO SAMPLE_USAGE (ExperimentID, SampleID, QuantityUsed, Unit, UsageDate, DisposalMethod) VALUES
(1, 1, 50.000, 'uL', '2026-10-02', 'Autoclave Waste'),
(2, 2, 5.000, 'g', '2026-10-05', 'Solvent Neutralization'),
(3, 3, 20.000, 'uL', '2026-10-08', 'Biohazard Incineration'),
(5, 1, 25.000, 'uL', '2026-10-15', 'Autoclave Waste'),
(2, 3, 30.000, 'uL', '2026-10-05', 'Biohazard Incineration');

-- 15. Insert CHEMICAL_MATERIAL
INSERT INTO CHEMICAL_MATERIAL (MaterialName, CASNumber, ChemicalFormula, HazardClass, AvailableQuantity, Unit, StorageRequirement, Status) VALUES
('Tris-EDTA Buffer Solution', '77-86-1', 'C4H11NO3', 'Non-Hazardous', 2500.000, 'mL', 'Room Temperature', 'In_Stock'),
('Dichloromethane Anhydrous', '75-09-2', 'CH2Cl2', 'Toxic', 1000.000, 'mL', 'Flammables Storage Locker', 'In_Stock'),
('Acetonitrile HPLC Grade', '75-05-8', 'CH3CN', 'Flammable', 3000.000, 'mL', 'Solvent Cabinet', 'In_Stock'),
('Ethidium Bromide Staining Solution', '1239-45-8', 'C21H20BrN3', 'Biohazard', 50.000, 'mL', 'Toxin Cabinet, Amber Bottle', 'In_Stock'),
('Hydrochloric Acid 37% Concentrated', '7647-01-0', 'HCl', 'Corrosive', 1500.000, 'mL', 'Acid Containment Vault', 'In_Stock');

-- 16. Insert MATERIAL_USAGE (M:N)
INSERT INTO MATERIAL_USAGE (ExperimentID, MaterialID, QuantityUsed, Unit, UsageDate, SafetyPrecautionVerified) VALUES
(1, 1, 250.000, 'mL', '2026-10-02', TRUE),
(1, 4, 2.500, 'mL', '2026-10-02', TRUE),
(2, 2, 150.000, 'mL', '2026-10-05', TRUE),
(3, 3, 500.000, 'mL', '2026-10-08', TRUE),
(5, 5, 20.000, 'mL', '2026-10-15', TRUE);

-- 17. Insert Weak Entity EXPERIMENT_RESULT
INSERT INTO EXPERIMENT_RESULT (ExperimentID, ResultNumber, ResultType, RecordedDate, ValueObservation, Unit, Summary, ValidityStatus) VALUES
(1, 1, 'Quantitative', '2026-10-02', 'Target plasmid cutting yield: 94.2%', '%', 'High cleavage efficiency achieved', 'Validated'),
(1, 2, 'Spectral', '2026-10-02', 'Excitation emission peak at 532 nm', 'nm', 'Spectroscopic band matches GFP reporter', 'Validated'),
(2, 1, 'Quantitative', '2026-10-05', 'Hydrodynamic radius measured at 48.6 nm', 'nm', 'Uniform monodisperse distribution', 'Validated'),
(2, 2, 'Qualitative', '2026-10-05', 'Zeta potential: -24.5 mV indicating good colloidal stability', 'mV', 'Stable colloidal formulation', 'Validated'),
(3, 1, 'Chromatographic', '2026-10-08', 'Major peak retention time at 14.2 minutes', 'min', 'Target fraction isolated with 98% purity', 'Preliminary'),
(5, 1, 'Quantitative', '2026-10-15', 'Protein melting midpoint Tm: 68.4°C', '°C', 'Thermal stability confirmed', 'Validated');

-- 18. Insert FUNDING Grants
INSERT INTO FUNDING (FundingSource, AgencyName, GrantNumber, TotalGrantAmount, Currency, AwardDate, StartDate, EndDate, Status) VALUES
('Government Agency', 'Department of Biotechnology (DBT)', 'DBT/MED/2025/9941', 5000000.00, 'INR', '2025-11-15', '2026-01-01', '2028-12-31', 'Active'),
('Industry Sponsor', 'Biocon Biologics Research Grant', 'BIO/ONCO/2026/04', 3500000.00, 'INR', '2026-01-20', '2026-03-01', '2027-08-31', 'Active'),
('Government Agency', 'Science & Engineering Research Board (SERB)', 'SERB/CRG/2026/0812', 4200000.00, 'INR', '2026-04-10', '2026-06-01', '2028-05-31', 'Approved');

-- 19. Insert PROJECT_FUNDING (M:N)
INSERT INTO PROJECT_FUNDING (ProjectID, FundingID, AllocatedAmount, DisbursementDate, FundingPurpose) VALUES
(1, 1, 3500000.00, '2026-01-05', 'Primary CRISPR Reagents & Consumables'),
(2, 2, 3500000.00, '2026-03-01', 'Nanoparticle Fabrication Facilities'),
(3, 3, 2200000.00, '2026-06-05', 'Quantum Dot Spectroscopy Equipment'),
(4, 1, 1500000.00, '2026-08-01', 'Phytoremediation Pilot Plant Construction');

-- 20. Insert RESEARCH_PUBLICATION
INSERT INTO RESEARCH_PUBLICATION (Title, PublicationType, JournalOrConference, PublicationDate, DOI, Status, ProjectID, CitationAcknowledgment) VALUES
('Precision CRISPR Cleavage using Synthetic Endonucleases', 'Journal Article', 'Nature Biotechnology', '2026-10-10', '10.1038/s41587-026-0182-4', 'Published', 1, 'Supported by DBT Grant DBT/MED/2025/9941'),
('Biodegradable Polymeric Nanocarriers in Oncology', 'Review Paper', 'Journal of Controlled Release', '2026-10-18', '10.1016/j.jconrel.2026.09.041', 'Published', 2, 'Supported by Biocon Grant BIO/ONCO/2026/04'),
('Optical Bandgap Tuning in Semiconductor Quantum Dots', 'Conference Paper', 'IEEE Nanotechnology Summit 2026', NULL, NULL, 'Accepted', 3, 'Supported by SERB Grant SERB/CRG/2026/0812');

-- 21. Insert PUBLICATION_AUTHORSHIP (M:N)
INSERT INTO PUBLICATION_AUTHORSHIP (ResearcherID, PublicationID, AuthorOrder, AuthorRole, IsCorrespondingAuthor) VALUES
(2, 1, 1, 'Lead Author', TRUE),
(1, 1, 2, 'Co-Author', FALSE),
(1, 2, 1, 'Lead Author', TRUE),
(2, 2, 2, 'Co-Author', FALSE),
(3, 3, 1, 'Lead Author', TRUE);

-- 22. Insert ASSISTANT_ALLOCATION (M:N)
INSERT INTO ASSISTANT_ALLOCATION (AssistantID, ExperimentID, AssignedDate, TaskRole, HoursLogged) VALUES
(6, 1, '2026-10-02', 'Plasmid Sample Aliquoting & Centrifugation', 6.50),
(7, 2, '2026-10-05', 'DLS Cuvette Loading & Calibration', 7.00),
(6, 3, '2026-10-08', 'HPLC Solvent Fraction Collection', 8.00),
(6, 5, '2026-10-15', 'Thermal Ramp Monitoring', 4.50);


-- ============================================================================
-- PHASE 2 (SECTION 5): DERIVED ATTRIBUTE QUERIES (COMPUTED ON-THE-FLY)
-- ============================================================================

-- 1. Project Duration (Months and Days)
SELECT
    p.ProjectID,
    p.ProjectTitle,
    p.StartDate,
    p.EndDate,
    p.Status,
    DATEDIFF(COALESCE(p.EndDate, CURDATE()), p.StartDate) AS DurationInDays,
    ROUND(DATEDIFF(COALESCE(p.EndDate, CURDATE()), p.StartDate) / 30.4375, 1) AS DurationInMonths
FROM RESEARCH_PROJECT p;

-- 2. Experiment Execution Duration (Minutes & Hours)
SELECT
    e.ExperimentID,
    e.ExperimentName,
    e.ExecutionDate,
    e.StartTime,
    e.EndTime,
    TIMESTAMPDIFF(MINUTE, e.StartTime, e.EndTime) AS DurationMinutes,
    ROUND(TIMESTAMPDIFF(MINUTE, e.StartTime, e.EndTime) / 60.0, 2) AS DurationHours
FROM EXPERIMENT e
WHERE e.StartTime IS NOT NULL AND e.EndTime IS NOT NULL;

-- 3. Total Cumulative Project Funding
SELECT
    p.ProjectID,
    p.ProjectTitle,
    p.Status,
    COUNT(pf.AllocationID) AS TotalFundingGrants,
    COALESCE(SUM(pf.AllocatedAmount), 0.00) AS TotalProjectFundingINR
FROM RESEARCH_PROJECT p
LEFT JOIN PROJECT_FUNDING pf ON p.ProjectID = pf.ProjectID
GROUP BY p.ProjectID, p.ProjectTitle, p.Status;

-- 4. Equipment Days Until Maintenance & Utilization
SELECT
    eq.EquipmentID,
    eq.EquipmentName,
    eq.LastMaintenanceDate,
    eq.NextMaintenanceDue,
    DATEDIFF(eq.NextMaintenanceDue, CURDATE()) AS DaysUntilMaintenance,
    CASE
        WHEN DATEDIFF(eq.NextMaintenanceDue, CURDATE()) < 0 THEN 'OVERDUE'
        WHEN DATEDIFF(eq.NextMaintenanceDue, CURDATE()) <= 14 THEN 'DUE_SOON'
        ELSE 'OK'
    END AS MaintenanceAlert,
    COUNT(ea.AllocationID) AS TotalExperimentRuns
FROM EQUIPMENT eq
LEFT JOIN EQUIPMENT_ALLOCATION ea ON eq.EquipmentID = ea.EquipmentID
GROUP BY eq.EquipmentID, eq.EquipmentName, eq.LastMaintenanceDate, eq.NextMaintenanceDue;

-- 5. Personnel Age Calculation
SELECT
    rp.PersonnelID,
    CONCAT(rp.FirstName, ' ', rp.LastName) AS FullName,
    rp.PersonnelType,
    rp.DateOfBirth,
    TIMESTAMPDIFF(YEAR, rp.DateOfBirth, CURDATE()) AS Age
FROM RESEARCH_PERSONNEL rp;


-- ============================================================================
-- PHASE 3 (SECTION 9): VERIFICATION QUERIES, CONSTRAINTS & MULTI-TABLE JOINS
-- ============================================================================

-- Q1: Table Record Count Verification
SELECT 'RESEARCH_PERSONNEL' t, COUNT(*) n FROM RESEARCH_PERSONNEL
UNION ALL SELECT 'PERSONNEL_PHONE', COUNT(*) FROM PERSONNEL_PHONE
UNION ALL SELECT 'LABORATORY', COUNT(*) FROM LABORATORY
UNION ALL SELECT 'RESEARCHER', COUNT(*) FROM RESEARCHER
UNION ALL SELECT 'SUPERVISOR', COUNT(*) FROM SUPERVISOR
UNION ALL SELECT 'RESEARCH_ASSISTANT', COUNT(*) FROM RESEARCH_ASSISTANT
UNION ALL SELECT 'RESEARCH_PROJECT', COUNT(*) FROM RESEARCH_PROJECT
UNION ALL SELECT 'PROJECT_ASSIGNMENT', COUNT(*) FROM PROJECT_ASSIGNMENT
UNION ALL SELECT 'EXPERIMENT', COUNT(*) FROM EXPERIMENT
UNION ALL SELECT 'EQUIPMENT', COUNT(*) FROM EQUIPMENT
UNION ALL SELECT 'EQUIPMENT_ALLOCATION', COUNT(*) FROM EQUIPMENT_ALLOCATION
UNION ALL SELECT 'SAMPLE', COUNT(*) FROM SAMPLE
UNION ALL SELECT 'SAMPLE_USAGE', COUNT(*) FROM SAMPLE_USAGE
UNION ALL SELECT 'CHEMICAL_MATERIAL', COUNT(*) FROM CHEMICAL_MATERIAL
UNION ALL SELECT 'MATERIAL_USAGE', COUNT(*) FROM MATERIAL_USAGE
UNION ALL SELECT 'EXPERIMENT_RESULT', COUNT(*) FROM EXPERIMENT_RESULT
UNION ALL SELECT 'FUNDING', COUNT(*) FROM FUNDING
UNION ALL SELECT 'PROJECT_FUNDING', COUNT(*) FROM PROJECT_FUNDING
UNION ALL SELECT 'RESEARCH_PUBLICATION', COUNT(*) FROM RESEARCH_PUBLICATION
UNION ALL SELECT 'PUBLICATION_AUTHORSHIP', COUNT(*) FROM PUBLICATION_AUTHORSHIP
UNION ALL SELECT 'ASSISTANT_ALLOCATION', COUNT(*) FROM ASSISTANT_ALLOCATION;

-- Intentional Constraint Violation Tests (UNCOMMENT AND RUN ONE BY ONE TO DEMO ERRORS):
-- INSERT INTO EQUIPMENT_ALLOCATION (AllocationID, ExperimentID, EquipmentID, AllocationStart, AllocationEnd, UsagePurpose) VALUES (1, 1, 1, '2026-10-02 09:00:00', '2026-10-02 14:00:00', 'Test'); -- Expect ERROR 1062 (Duplicate PK)
-- INSERT INTO EXPERIMENT (ExperimentName, Objective, PlannedDate, ProtocolReference, ProjectID, LeadResearcherID, LabID) VALUES ('Trial', 'Test', '2026-11-01', 'SOP-01', 1, 999, 1); -- Expect ERROR 1452 (Foreign Key violation)
-- DELETE FROM LABORATORY WHERE LabID = 1; -- Expect ERROR 1451 (Parent Restrict deletion blocked)
-- INSERT INTO PROJECT_ASSIGNMENT (ResearcherID, ProjectID, RoleInProject, AssignmentStartDate, HoursPerWeek) VALUES (1, 1, 'Research Scholar', '2026-11-01', 85); -- Expect ERROR 3819 (CHECK chk_hours_per_week)
-- INSERT INTO CHEMICAL_MATERIAL (MaterialName, CASNumber, AvailableQuantity, Unit, StorageRequirement) VALUES ('Test Reagent', '9999-99-9', -10.500, 'g', 'Vault'); -- Expect ERROR 3819 (CHECK chk_material_qty)
-- INSERT INTO CHEMICAL_MATERIAL (MaterialName, CASNumber, AvailableQuantity, Unit, StorageRequirement) VALUES ('Duplicate Buffer', '77-86-1', 500.0, 'mL', 'Room Temp'); -- Expect ERROR 1062 (UNIQUE CASNumber)
-- INSERT INTO PUBLICATION_AUTHORSHIP (ResearcherID, PublicationID, AuthorOrder, AuthorRole) VALUES (3, 1, 1, 'Lead Author'); -- Expect ERROR 1062 (UNIQUE uq_pub_order)
-- INSERT INTO RESEARCH_PROJECT (ProjectTitle, Description, StartDate, EndDate, LabID, SupervisorID) VALUES (NULL, 'Test', '2026-01-01', '2026-12-31', 1, 4); -- Expect ERROR 1048 (NOT NULL ProjectTitle)

-- Q2: Full Research Audit Trail (5-Table JOIN)
SELECT
    e.ExperimentID,
    e.ExperimentName,
    p.ProjectTitle,
    CONCAT(rp_s.FirstName, ' ', rp_s.LastName) AS Supervisor,
    l.LabName,
    CONCAT(rp_r.FirstName, ' ', rp_r.LastName) AS LeadResearcher,
    e.Status
FROM EXPERIMENT e
JOIN RESEARCH_PROJECT p ON e.ProjectID = p.ProjectID
JOIN SUPERVISOR s ON p.SupervisorID = s.SupervisorID
JOIN RESEARCH_PERSONNEL rp_s ON s.SupervisorID = rp_s.PersonnelID
JOIN LABORATORY l ON e.LabID = l.LabID
JOIN RESEARCHER r ON e.LeadResearcherID = r.ResearcherID
JOIN RESEARCH_PERSONNEL rp_r ON r.ResearcherID = rp_r.PersonnelID
ORDER BY e.ExperimentID;

-- Q3: Equipment Timeslot Allocations and Utilization (3-Table JOIN)
SELECT
    e.ExperimentID,
    e.ExperimentName,
    eq.EquipmentName,
    eq.SerialNumber,
    ea.AllocationStart,
    ea.AllocationEnd,
    ea.UsagePurpose
FROM EXPERIMENT e
JOIN EQUIPMENT_ALLOCATION ea ON e.ExperimentID = ea.ExperimentID
JOIN EQUIPMENT eq ON ea.EquipmentID = eq.EquipmentID
ORDER BY ea.AllocationStart;

-- Q4: Chemical Reagent Consumption and Safety Verification (3-Table JOIN)
SELECT
    e.ExperimentID,
    e.ExperimentName,
    cm.MaterialName,
    cm.CASNumber,
    cm.HazardClass,
    mu.QuantityUsed,
    mu.Unit,
    mu.SafetyPrecautionVerified
FROM EXPERIMENT e
JOIN MATERIAL_USAGE mu ON e.ExperimentID = mu.ExperimentID
JOIN CHEMICAL_MATERIAL cm ON mu.MaterialID = cm.MaterialID
ORDER BY e.ExperimentID;

-- Q5: Empirical Results Generated by Experiments (Weak Entity JOIN)
SELECT
    r.ExperimentID,
    r.ResultNumber,
    e.ExperimentName,
    r.ResultType,
    r.RecordedDate,
    r.ValueObservation,
    r.ValidityStatus
FROM EXPERIMENT_RESULT r
JOIN EXPERIMENT e ON r.ExperimentID = e.ExperimentID
ORDER BY r.ExperimentID, r.ResultNumber;

-- Q6: Lossless-Join Decomposition Verification Query
SELECT
    (SELECT COUNT(*) FROM EXPERIMENT) AS exp_original,
    (SELECT COUNT(*) FROM EXPERIMENT e
     JOIN RESEARCH_PROJECT p ON e.ProjectID = p.ProjectID
     JOIN LABORATORY l ON e.LabID = l.LabID
     JOIN RESEARCHER r ON e.LeadResearcherID = r.ResearcherID) AS exp_after_join;

-- Q7: Functional Dependency Verification Query (Checking F9: ProjectID -> SupervisorID)
SELECT ProjectID, COUNT(DISTINCT SupervisorID) AS supervisor_count
FROM RESEARCH_PROJECT
GROUP BY ProjectID
HAVING supervisor_count > 1;

CREATE TABLE IF NOT EXISTS LAB_AUDIT_LOG (
    AuditID INT AUTO_INCREMENT PRIMARY KEY,
    EntityType VARCHAR(40) NOT NULL,
    EntityID INT NOT NULL,
    ActionSummary VARCHAR(200) NOT NULL,
    MetricValue DECIMAL(10,2) NULL,
    AlertLevel ENUM('INFO', 'WARNING', 'CRITICAL') NOT NULL DEFAULT 'INFO',
    LoggedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS RESEARCHER_WORKLOAD_REPORT (
    ReportID INT AUTO_INCREMENT PRIMARY KEY,
    ResearcherID INT NOT NULL,
    FullName VARCHAR(110) NOT NULL,
    TotalActiveProjects INT NOT NULL DEFAULT 0,
    TotalWeeklyHours INT NOT NULL DEFAULT 0,
    WorkloadStatus ENUM('UNDERUTILIZED', 'OPTIMAL', 'AT_CAPACITY', 'OVERLOADED') NOT NULL,
    ExperimentsLed INT NOT NULL DEFAULT 0,
    EvaluatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_workload_researcher (ResearcherID),
    CONSTRAINT fk_workload_researcher FOREIGN KEY (ResearcherID)
        REFERENCES RESEARCHER(ResearcherID)
        ON UPDATE CASCADE ON DELETE CASCADE
);

DROP PROCEDURE IF EXISTS sp_audit_funding_utilization_cursor;
DELIMITER //
CREATE PROCEDURE sp_audit_funding_utilization_cursor(
    OUT p_grants_audited INT
)
BEGIN
    DECLARE v_funding_id INT;
    DECLARE v_grant_num VARCHAR(80);
    DECLARE v_agency VARCHAR(150);
    DECLARE v_total_amt DECIMAL(14,2);
    DECLARE v_disbursed_amt DECIMAL(14,2);
    DECLARE v_util_pct DECIMAL(6,2);
    DECLARE v_risk_status VARCHAR(40);
    DECLARE v_alert ENUM('INFO', 'WARNING', 'CRITICAL');
    DECLARE v_done TINYINT DEFAULT 0;

    DECLARE cur_grants CURSOR FOR
        SELECT
            f.FundingID,
            f.GrantNumber,
            f.AgencyName,
            f.TotalGrantAmount,
            COALESCE(SUM(pf.AllocatedAmount), 0.00) AS DisbursedAmount
        FROM FUNDING f
        LEFT JOIN PROJECT_FUNDING pf ON f.FundingID = pf.FundingID
        GROUP BY f.FundingID, f.GrantNumber, f.AgencyName, f.TotalGrantAmount
        ORDER BY f.FundingID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_grants_audited = -1;
        RESIGNAL;
    END;

    SET p_grants_audited = 0;

    START TRANSACTION;
    OPEN cur_grants;

    read_loop: LOOP
        FETCH cur_grants INTO v_funding_id, v_grant_num, v_agency, v_total_amt, v_disbursed_amt;
        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;

        IF v_total_amt <= 0 THEN
            SET v_util_pct = 0.00;
        ELSE
            SET v_util_pct = ROUND((v_disbursed_amt / v_total_amt) * 100.00, 2);
        END IF;

        IF v_disbursed_amt > v_total_amt THEN
            SET v_risk_status = 'OVER_ALLOCATED';
            SET v_alert = 'CRITICAL';
        ELSEIF v_util_pct >= 95.00 THEN
            SET v_risk_status = 'FULLY_COMMITTED';
            SET v_alert = 'WARNING';
        ELSEIF v_util_pct > 0.00 THEN
            SET v_risk_status = 'AVAILABLE_BALANCE';
            SET v_alert = 'INFO';
        ELSE
            SET v_risk_status = 'UNALLOCATED';
            SET v_alert = 'INFO';
        END IF;

        INSERT INTO LAB_AUDIT_LOG (EntityType, EntityID, ActionSummary, MetricValue, AlertLevel)
        VALUES (
            'FUNDING',
            v_funding_id,
            CONCAT('Grant ', v_grant_num, ' [', v_risk_status, '] - Disbursed INR ',
                   FORMAT(v_disbursed_amt, 2), ' of ', FORMAT(v_total_amt, 2)),
            v_util_pct,
            v_alert
        );

        SET p_grants_audited = p_grants_audited + 1;
    END LOOP;

    CLOSE cur_grants;
    COMMIT;
END //
DELIMITER ;

-- Execution:
SET @audited = 0;
CALL sp_audit_funding_utilization_cursor(@audited);
SELECT @audited AS TotalGrantsAudited;

SELECT AuditID, EntityType, EntityID, ActionSummary, MetricValue, AlertLevel
FROM LAB_AUDIT_LOG
WHERE EntityType = 'FUNDING'
ORDER BY AuditID;

DROP PROCEDURE IF EXISTS sp_evaluate_researcher_workload_cursor;
DELIMITER //
CREATE PROCEDURE sp_evaluate_researcher_workload_cursor(
    OUT p_researchers_evaluated INT
)
BEGIN
    DECLARE v_res_id INT;
    DECLARE v_full_name VARCHAR(110);
    DECLARE v_active_projects INT DEFAULT 0;
    DECLARE v_weekly_hours INT DEFAULT 0;
    DECLARE v_exp_count INT DEFAULT 0;
    DECLARE v_status ENUM('UNDERUTILIZED', 'OPTIMAL', 'AT_CAPACITY', 'OVERLOADED');
    DECLARE v_done TINYINT DEFAULT 0;

    DECLARE cur_researchers CURSOR FOR
        SELECT r.ResearcherID, CONCAT(rp.FirstName, ' ', rp.LastName)
        FROM RESEARCHER r
        JOIN RESEARCH_PERSONNEL rp ON r.ResearcherID = rp.PersonnelID
        WHERE rp.Status = 'Active'
        ORDER BY r.ResearcherID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_researchers_evaluated = -1;
        RESIGNAL;
    END;

    SET p_researchers_evaluated = 0;

    START TRANSACTION;
    OPEN cur_researchers;

    res_loop: LOOP
        FETCH cur_researchers INTO v_res_id, v_full_name;
        IF v_done = 1 THEN
            LEAVE res_loop;
        END IF;

        SELECT
            COUNT(DISTINCT pa.ProjectID),
            COALESCE(SUM(pa.HoursPerWeek), 0)
        INTO v_active_projects, v_weekly_hours
        FROM PROJECT_ASSIGNMENT pa
        JOIN RESEARCH_PROJECT p ON pa.ProjectID = p.ProjectID
        WHERE pa.ResearcherID = v_res_id
          AND pa.AssignmentEndDate IS NULL
          AND p.Status IN ('Proposed', 'Active');

        SELECT COUNT(*)
        INTO v_exp_count
        FROM EXPERIMENT
        WHERE LeadResearcherID = v_res_id;

        IF v_weekly_hours > 50 THEN
            SET v_status = 'OVERLOADED';
        ELSEIF v_weekly_hours = 50 THEN
            SET v_status = 'AT_CAPACITY';
        ELSEIF v_weekly_hours >= 20 THEN
            SET v_status = 'OPTIMAL';
        ELSE
            SET v_status = 'UNDERUTILIZED';
        END IF;

        INSERT INTO RESEARCHER_WORKLOAD_REPORT (
            ResearcherID, FullName, TotalActiveProjects,
            TotalWeeklyHours, WorkloadStatus, ExperimentsLed, EvaluatedAt
        )
        VALUES (
            v_res_id, v_full_name, v_active_projects,
            v_weekly_hours, v_status, v_exp_count, CURRENT_TIMESTAMP
        )
        ON DUPLICATE KEY UPDATE
            FullName = VALUES(FullName),
            TotalActiveProjects = VALUES(TotalActiveProjects),
            TotalWeeklyHours = VALUES(TotalWeeklyHours),
            WorkloadStatus = VALUES(WorkloadStatus),
            ExperimentsLed = VALUES(ExperimentsLed),
            EvaluatedAt = CURRENT_TIMESTAMP;

        SET p_researchers_evaluated = p_researchers_evaluated + 1;
    END LOOP;

    CLOSE cur_researchers;
    COMMIT;
END //
DELIMITER ;

-- Execution:
SET @evaluated = 0;
CALL sp_evaluate_researcher_workload_cursor(@evaluated);
SELECT @evaluated AS ResearchersEvaluated;

SELECT ResearcherID, FullName, TotalActiveProjects, TotalWeeklyHours, WorkloadStatus, ExperimentsLed
FROM RESEARCHER_WORKLOAD_REPORT
ORDER BY ResearcherID;

DROP PROCEDURE IF EXISTS sp_record_sample_consumption;
DELIMITER //
CREATE PROCEDURE sp_record_sample_consumption(
    IN  p_experiment_id INT,
    IN  p_sample_id     INT,
    IN  p_qty_used      DECIMAL(10,3),
    IN  p_unit          VARCHAR(20),
    IN  p_disposal      VARCHAR(100),
    OUT p_usage_id      INT,
    OUT p_status_msg    VARCHAR(255)
)
BEGIN
    DECLARE v_exp_status VARCHAR(20);
    DECLARE v_smp_status VARCHAR(20);
    DECLARE v_smp_unit VARCHAR(20);
    DECLARE v_avail_qty DECIMAL(10,3);
    DECLARE v_new_qty DECIMAL(10,3);
    DECLARE v_not_found TINYINT DEFAULT 0;
    DECLARE v_err_msg VARCHAR(255);

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_not_found = 1;

    DECLARE EXIT HANDLER FOR 1452
    BEGIN
        ROLLBACK;
        SET p_usage_id = -1;
        SET p_status_msg = 'ERROR (1452): Referential integrity violation - invalid ExperimentID or SampleID.';
    END;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_err_msg = MESSAGE_TEXT;
        ROLLBACK;
        SET p_usage_id = -1;
        SET p_status_msg = CONCAT('FAILED: ', COALESCE(v_err_msg, 'Database error; transaction rolled back.'));
    END;

    IF p_qty_used IS NULL OR p_qty_used <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'QuantityUsed must be strictly greater than zero.';
    END IF;

    START TRANSACTION;

    SET v_not_found = 0;
    SELECT Status INTO v_exp_status
    FROM EXPERIMENT
    WHERE ExperimentID = p_experiment_id
    FOR UPDATE;

    IF v_not_found = 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ExperimentID does not exist in EXPERIMENT.';
    END IF;

    IF v_exp_status NOT IN ('Scheduled', 'Running') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Samples can only be consumed by Scheduled or Running experiments.';
    END IF;

    SET v_not_found = 0;
    SELECT Status, Unit, QuantityAvailable
    INTO v_smp_status, v_smp_unit, v_avail_qty
    FROM SAMPLE
    WHERE SampleID = p_sample_id
    FOR UPDATE;

    IF v_not_found = 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SampleID does not exist in SAMPLE inventory.';
    END IF;

    IF v_smp_status IN ('Consumed', 'Expired', 'Disposed') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Sample is marked Consumed, Expired, or Disposed and cannot be allocated.';
    END IF;

    IF v_smp_unit <> p_unit THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Unit mismatch between requested consumption unit and stored sample unit.';
    END IF;

    IF p_qty_used > v_avail_qty THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Insufficient sample quantity available in storage.';
    END IF;

    INSERT INTO SAMPLE_USAGE (ExperimentID, SampleID, QuantityUsed, Unit, UsageDate, DisposalMethod)
    VALUES (p_experiment_id, p_sample_id, p_qty_used, p_unit, CURDATE(), p_disposal);

    SET p_usage_id = LAST_INSERT_ID();
    SET v_new_qty = v_avail_qty - p_qty_used;

    UPDATE SAMPLE
    SET QuantityAvailable = v_new_qty,
        Status = CASE WHEN v_new_qty = 0.000 THEN 'Consumed' ELSE Status END
    WHERE SampleID = p_sample_id;

    INSERT INTO LAB_AUDIT_LOG (EntityType, EntityID, ActionSummary, MetricValue, AlertLevel)
    VALUES (
        'SAMPLE',
        p_sample_id,
        CONCAT('Experiment #', p_experiment_id, ' consumed ', p_qty_used, ' ', p_unit, '; remaining: ', v_new_qty, ' ', p_unit),
        v_new_qty,
        IF(v_new_qty = 0.000, 'WARNING', 'INFO')
    );

    COMMIT;
    SET p_status_msg = CONCAT('SUCCESS: Recorded UsageID ', p_usage_id, '. Remaining stock: ', v_new_qty, ' ', p_unit);
END //
DELIMITER ;

-- Execution Tests (all 3 handle errors cleanly via EXIT HANDLER):
-- Test A: Valid consumption on Running Experiment #3, Sample #3 (180.000 uL available)
CALL sp_record_sample_consumption(3, 3, 30.000, 'uL', 'Biohazard Incineration', @uid, @msg);
SELECT @uid AS UsageID, @msg AS StatusMessage;

-- Test B: Over-request on Sample #4 (only 10.000 mL available -> returns @uid_fail = -1)
CALL sp_record_sample_consumption(3, 4, 25.000, 'mL', 'Chemical Neutralization', @uid_fail, @msg_fail);
SELECT @uid_fail AS UsageID, @msg_fail AS StatusMessage;

-- Test C: Non-existent SampleID = 999 -> returns @uid_nf = -1
CALL sp_record_sample_consumption(3, 999, 5.000, 'mL', 'None', @uid_nf, @msg_nf);
SELECT @uid_nf AS UsageID, @msg_nf AS StatusMessage;

-- ----------------------------------------------------------------------------
-- 4.5 Stored Procedure 2: sp_complete_experiment_workflow
-- ----------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_complete_experiment_workflow;
DELIMITER //
CREATE PROCEDURE sp_complete_experiment_workflow(
    IN    p_experiment_id INT,
    IN    p_end_time      TIME,
    INOUT p_validity_note VARCHAR(255),
    OUT   p_duration_mins INT,
    OUT   p_result_count  INT
)
BEGIN
    DECLARE v_cur_status VARCHAR(20);
    DECLARE v_start_time TIME;
    DECLARE v_not_found TINYINT DEFAULT 0;
    DECLARE v_err_msg VARCHAR(255);

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_not_found = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_err_msg = MESSAGE_TEXT;
        ROLLBACK;
        SET p_duration_mins = -1;
        SET p_result_count = 0;
        SET p_validity_note = CONCAT('REJECTED: ', COALESCE(v_err_msg, 'Workflow error; rolled back.'));
    END;

    START TRANSACTION;

    SELECT Status, StartTime
    INTO v_cur_status, v_start_time
    FROM EXPERIMENT
    WHERE ExperimentID = p_experiment_id
    FOR UPDATE;

    IF v_not_found = 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ExperimentID not found.';
    END IF;

    IF v_cur_status <> 'Running' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Only an experiment in Running status can be completed.';
    END IF;

    IF v_start_time IS NULL OR p_end_time IS NULL OR p_end_time < v_start_time THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid EndTime: cannot precede experiment StartTime.';
    END IF;

    SELECT COUNT(*)
    INTO p_result_count
    FROM EXPERIMENT_RESULT
    WHERE ExperimentID = p_experiment_id;

    IF p_result_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Completion blocked (BR-15): At least one EXPERIMENT_RESULT must be recorded before completion.';
    END IF;

    SET p_duration_mins = TIMESTAMPDIFF(MINUTE, v_start_time, p_end_time);

    UPDATE EXPERIMENT
    SET EndTime = p_end_time,
        Status = 'Completed'
    WHERE ExperimentID = p_experiment_id;

    UPDATE EQUIPMENT eq
    JOIN EQUIPMENT_ALLOCATION ea ON eq.EquipmentID = ea.EquipmentID
    SET eq.AvailabilityStatus = 'Available'
    WHERE ea.ExperimentID = p_experiment_id
      AND ea.AllocationStatus IN ('Reserved', 'In_Progress');

    UPDATE EQUIPMENT_ALLOCATION
    SET AllocationStatus = 'Completed'
    WHERE ExperimentID = p_experiment_id
      AND AllocationStatus IN ('Reserved', 'In_Progress');

    SET p_validity_note = CONCAT(
        'CERTIFIED: ', COALESCE(p_validity_note, 'Protocol verified'),
        ' [Results: ', p_result_count, ', Runtime: ', p_duration_mins, ' mins]'
    );

    COMMIT;
END //
DELIMITER ;

-- ----------------------------------------------------------------------------
-- 4.6 Function 1: fn_calc_grant_utilization_pct
-- ----------------------------------------------------------------------------
DROP FUNCTION IF EXISTS fn_calc_grant_utilization_pct;
DELIMITER //
CREATE FUNCTION fn_calc_grant_utilization_pct(p_funding_id INT)
RETURNS DECIMAL(6,2)
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(14,2);
    DECLARE v_disbursed DECIMAL(14,2) DEFAULT 0.00;
    DECLARE v_not_found TINYINT DEFAULT 0;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_not_found = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION RETURN -1.00;

    SELECT TotalGrantAmount
    INTO v_total
    FROM FUNDING
    WHERE FundingID = p_funding_id;

    IF v_not_found = 1 OR v_total IS NULL OR v_total <= 0 THEN
        RETURN 0.00;
    END IF;

    SELECT COALESCE(SUM(AllocatedAmount), 0.00)
    INTO v_disbursed
    FROM PROJECT_FUNDING
    WHERE FundingID = p_funding_id;

    RETURN ROUND((v_disbursed / v_total) * 100.00, 2);
END //
DELIMITER ;

-- Execution:
SELECT
    FundingID,
    GrantNumber,
    TotalGrantAmount,
    fn_calc_grant_utilization_pct(FundingID) AS UtilizationPct
FROM FUNDING
ORDER BY FundingID;

-- Edge case: non-existent FundingID = 999
SELECT fn_calc_grant_utilization_pct(999) AS MissingGrantFallback;

-- ----------------------------------------------------------------------------
-- 4.7 Function 2: fn_check_lab_biosafety_compliance
-- ----------------------------------------------------------------------------
DROP FUNCTION IF EXISTS fn_check_lab_biosafety_compliance;
DELIMITER //
CREATE FUNCTION fn_check_lab_biosafety_compliance(
    p_lab_id INT,
    p_required_bsl VARCHAR(10)
)
RETURNS VARCHAR(80)
READS SQL DATA
BEGIN
    DECLARE v_lab_bsl VARCHAR(10);
    DECLARE v_op_status VARCHAR(25);
    DECLARE v_capacity INT DEFAULT 0;
    DECLARE v_assigned_cnt INT DEFAULT 0;
    DECLARE v_lab_rank INT DEFAULT 0;
    DECLARE v_req_rank INT DEFAULT 0;
    DECLARE v_not_found TINYINT DEFAULT 0;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_not_found = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION RETURN 'ERROR: Evaluation Failed';

    SET v_req_rank = CASE p_required_bsl
        WHEN 'BSL-1' THEN 1
        WHEN 'BSL-2' THEN 2
        WHEN 'BSL-3' THEN 3
        WHEN 'BSL-4' THEN 4
        ELSE 0
    END;

    IF v_req_rank = 0 THEN
        RETURN 'ERROR: Invalid BSL Rating';
    END IF;

    SELECT SafetyRating, OperationalStatus, Capacity
    INTO v_lab_bsl, v_op_status, v_capacity
    FROM LABORATORY
    WHERE LabID = p_lab_id;

    IF v_not_found = 1 THEN
        RETURN 'ERROR: Lab Not Found';
    END IF;

    IF v_op_status <> 'Operational' THEN
        RETURN CONCAT('BLOCKED: Lab ', v_op_status);
    END IF;

    SET v_lab_rank = CASE v_lab_bsl
        WHEN 'BSL-1' THEN 1
        WHEN 'BSL-2' THEN 2
        WHEN 'BSL-3' THEN 3
        WHEN 'BSL-4' THEN 4
        ELSE 0
    END;

    IF v_lab_rank < v_req_rank THEN
        RETURN CONCAT('NON_COMPLIANT: Requires ', p_required_bsl, ' (Lab is ', v_lab_bsl, ')');
    END IF;

    SELECT COUNT(*)
    INTO v_assigned_cnt
    FROM RESEARCHER r
    JOIN RESEARCH_PERSONNEL rp ON r.ResearcherID = rp.PersonnelID
    WHERE r.PrimaryLabID = p_lab_id
      AND rp.Status = 'Active';

    IF v_assigned_cnt >= v_capacity THEN
        RETURN 'NON_COMPLIANT: Lab At Full Capacity';
    END IF;

    RETURN CONCAT('COMPLIANT: ', v_lab_bsl, ' Operational (', v_assigned_cnt, '/', v_capacity, ' staff)');
END //
DELIMITER ;

-- Execution:
SELECT
    LabID,
    LabName,
    SafetyRating,
    fn_check_lab_biosafety_compliance(LabID, 'BSL-3') AS BSL3_Check
FROM LABORATORY
ORDER BY LabID;

SELECT
    fn_check_lab_biosafety_compliance(99, 'BSL-2') AS MissingLabCheck,
    fn_check_lab_biosafety_compliance(2, 'BSL-9') AS InvalidBSLCheck;

-- ----------------------------------------------------------------------------
-- 4.8 Trigger 1: trg_before_equipment_allocation_guard
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_before_equipment_allocation_guard;
DELIMITER //
CREATE TRIGGER trg_before_equipment_allocation_guard
BEFORE INSERT ON EQUIPMENT_ALLOCATION
FOR EACH ROW
BEGIN
    DECLARE v_eq_status VARCHAR(25);
    DECLARE v_lab_status VARCHAR(25);
    DECLARE v_overlap_count INT DEFAULT 0;
    DECLARE v_not_found TINYINT DEFAULT 0;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_not_found = 1;

    IF NEW.AllocationEnd <= NEW.AllocationStart THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid Window: AllocationEnd must be strictly after AllocationStart.';
    END IF;

    SELECT AvailabilityStatus
    INTO v_eq_status
    FROM EQUIPMENT
    WHERE EquipmentID = NEW.EquipmentID;

    IF v_eq_status IN ('Under_Maintenance', 'Retired') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Equipment Unavailable: Under_Maintenance or Retired instruments cannot be allocated.';
    END IF;

    SELECT l.OperationalStatus
    INTO v_lab_status
    FROM EXPERIMENT e
    JOIN LABORATORY l ON e.LabID = l.LabID
    WHERE e.ExperimentID = NEW.ExperimentID;

    IF v_lab_status <> 'Operational' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Facility Unavailable: Target experiment laboratory is not Operational.';
    END IF;

    SELECT COUNT(*)
    INTO v_overlap_count
    FROM EQUIPMENT_ALLOCATION
    WHERE EquipmentID = NEW.EquipmentID
      AND AllocationStatus IN ('Reserved', 'In_Progress')
      AND NEW.AllocationStart < AllocationEnd
      AND NEW.AllocationEnd > AllocationStart;

    IF v_overlap_count > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Scheduling Conflict: Equipment already has an overlapping Reserved/In_Progress slot.';
    END IF;
END //
DELIMITER ;

-- ----------------------------------------------------------------------------
-- 4.9 Trigger 2: trg_after_experiment_status_audit
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_after_experiment_status_audit;
DELIMITER //
CREATE TRIGGER trg_after_experiment_status_audit
AFTER UPDATE ON EXPERIMENT
FOR EACH ROW
BEGIN
    IF OLD.Status = 'Cancelled' AND NEW.Status IN ('Running', 'Completed') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Workflow Error: A Cancelled experiment cannot resume or transition to Completed.';
    END IF;

    IF OLD.Status = 'Completed' AND NEW.Status IN ('Planned', 'Scheduled', 'Running') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Audit Integrity Error: Completed experiment records are locked and cannot revert.';
    END IF;

    IF OLD.Status <> NEW.Status THEN
        IF NEW.Status = 'Cancelled' THEN
            UPDATE EQUIPMENT_ALLOCATION
            SET AllocationStatus = 'Cancelled'
            WHERE ExperimentID = NEW.ExperimentID
              AND AllocationStatus IN ('Reserved', 'In_Progress');
        END IF;

        INSERT INTO LAB_AUDIT_LOG (EntityType, EntityID, ActionSummary, AlertLevel)
        VALUES (
            'EXPERIMENT',
            NEW.ExperimentID,
            CONCAT('Status changed from ', OLD.Status, ' to ', NEW.Status,
                   ' (LeadResearcherID=', NEW.LeadResearcherID, ')'),
            IF(NEW.Status IN ('Failed', 'Cancelled'), 'WARNING', 'INFO')
        );
    END IF;
END //
DELIMITER ;

SET @note = 'HPLC purity verified at 98%';
CALL sp_complete_experiment_workflow(3, '16:15:00', @note, @mins, @rcnt);
SELECT @note AS CertificationNote, @mins AS DurationMinutes, @rcnt AS RecordedResults;

-- Test B: Attempt premature closure on Scheduled Experiment #4 (0 results -> returns REJECTED cleanly)
SET @note_err = 'Attempt early closure';
CALL sp_complete_experiment_workflow(4, '13:00:00', @note_err, @mins_err, @rcnt_err);
SELECT @note_err AS CertificationNote, @mins_err AS DurationMinutes, @rcnt_err AS RecordedResults;

-- Test B: Valid non-overlapping afternoon slot on Equipment #4 (Allowed & Saved)
INSERT INTO EQUIPMENT_ALLOCATION (ExperimentID, EquipmentID, AllocationStart, AllocationEnd, UsagePurpose)
VALUES (4, 4, '2026-10-12 14:00:00', '2026-10-12 16:30:00', 'Follow-up Emission Scan');

-- Trigger 2 Execution:
-- Test A: Cancel Scheduled Experiment #4 -> auto-cancels its equipment bookings & logs audit
UPDATE EXPERIMENT SET Status = 'Cancelled' WHERE ExperimentID = 4;
SELECT AllocationID, ExperimentID, AllocationStatus FROM EQUIPMENT_ALLOCATION WHERE ExperimentID = 4;
SELECT AuditID, EntityType, EntityID, ActionSummary, AlertLevel FROM LAB_AUDIT_LOG WHERE EntityType = 'EXPERIMENT';
