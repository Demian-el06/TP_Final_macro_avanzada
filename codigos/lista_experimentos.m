function E = lista_experimentos()
% LISTA_EXPERIMENTOS  Experimentos que corre main.m.
%
% Cada experimento es una corrida de modelo_fiscal.mod con distintas
% opciones del macroprocesador (ver el encabezado del .mod):
%   NLAG    rezago de implementación en trimestres (1 = sin rezago)
%   REGIMEN 1 suma fija, 2 distorsivo con deuda, 3 presupuesto equilibrado
%   SIM     1 IRFs, 2 G^B permanente, 3 guerra, 4 inversión pública permanente
%   GAMMAG  productividad del capital público
%   BBAR    deuda / producto trimestral de EE
%   TRBAR   transferencias / producto de EE
%   CANON   1 = RBC canónico sin gobierno

E = struct('etiqueta', {}, 'descripcion', {}, 'tipo', {}, 'flags', {});

% ---------- 1. Réplica de Baxter y King (sin rezago ni deuda) ----------
bk = {'-DNLAG=1', '-DBBAR=0'};
E = agregar(E, 'bk_perm_sumafija', 'B&K: G^B permanente, suma fija', 'pf', ...
            [bk, {'-DREGIMEN=1', '-DSIM=2', '-DGAMMAG=0'}]);
E = agregar(E, 'bk_perm_sinimpuesto', 'B&K: G^B permanente, sin impuesto distorsivo (tau = 0)', 'pf', ...
            [bk, {'-DREGIMEN=1', '-DSIM=2', '-DGAMMAG=0', '-DTRBAR=-0.2'}]);
E = agregar(E, 'bk_perm_presupuesto', 'B&K: G^B permanente, presupuesto equilibrado', 'pf', ...
            [bk, {'-DREGIMEN=3', '-DSIM=2', '-DGAMMAG=0'}]);
E = agregar(E, 'bk_guerra_sumafija', 'B&K: guerra de 16 trimestres, suma fija', 'pf', ...
            [bk, {'-DREGIMEN=1', '-DSIM=3', '-DGAMMAG=0'}]);
E = agregar(E, 'bk_guerra_presupuesto', 'B&K: guerra de 16 trimestres, presupuesto equilibrado', 'pf', ...
            [bk, {'-DREGIMEN=3', '-DSIM=3', '-DGAMMAG=0'}]);
E = agregar(E, 'bk_invpub_g000', 'B&K: inversión pública permanente, gamma = 0', 'pf', ...
            [bk, {'-DREGIMEN=1', '-DSIM=4', '-DGAMMAG=0'}]);
E = agregar(E, 'bk_invpub_g005', 'B&K: inversión pública permanente, gamma = 0.05', 'pf', ...
            [bk, {'-DREGIMEN=1', '-DSIM=4', '-DGAMMAG=0.05'}]);
E = agregar(E, 'bk_invpub_g010', 'B&K: inversión pública permanente, gamma = 0.10', 'pf', ...
            [bk, {'-DREGIMEN=1', '-DSIM=4', '-DGAMMAG=0.1'}]);

% ---------- 2. Modelo canónico vs. modelo completo (shock de TFP) ------
E = agregar(E, 'canonico', 'RBC canónico (sin gobierno)', 'irf', ...
            {'-DCANON=1', '-DNLAG=1', '-DREGIMEN=1', '-DSIM=1'});
E = agregar(E, 'base', 'Modelo base: N = 12, distorsivo con deuda, gamma = 0.05', 'irf', ...
            {'-DNLAG=12', '-DREGIMEN=2', '-DSIM=1', '-DGAMMAG=0.05', '-DBBAR=1.66'});

% ---------- 3. Rezagos de implementación (Leeper, Walker y Yang) -------
deuda = {'-DSIM=1', '-DBBAR=1.66'};
E = agregar(E, 'sf_N1',  'Suma fija, N = 1',  'irf', [deuda, {'-DREGIMEN=1', '-DNLAG=1',  '-DGAMMAG=0.05'}]);
E = agregar(E, 'sf_N4',  'Suma fija, N = 4',  'irf', [deuda, {'-DREGIMEN=1', '-DNLAG=4',  '-DGAMMAG=0.05'}]);
E = agregar(E, 'sf_N12', 'Suma fija, N = 12', 'irf', [deuda, {'-DREGIMEN=1', '-DNLAG=12', '-DGAMMAG=0.05'}]);
E = agregar(E, 'dist_N1', 'Distorsivo con deuda, N = 1', 'irf', [deuda, {'-DREGIMEN=2', '-DNLAG=1', '-DGAMMAG=0.05'}]);
E = agregar(E, 'dist_N4', 'Distorsivo con deuda, N = 4', 'irf', [deuda, {'-DREGIMEN=2', '-DNLAG=4', '-DGAMMAG=0.05'}]);
E = agregar(E, 'dist_N12_g000', 'Distorsivo con deuda, N = 12, gamma = 0',    'irf', [deuda, {'-DREGIMEN=2', '-DNLAG=12', '-DGAMMAG=0'}]);
E = agregar(E, 'dist_N12_g010', 'Distorsivo con deuda, N = 12, gamma = 0.10', 'irf', [deuda, {'-DREGIMEN=2', '-DNLAG=12', '-DGAMMAG=0.1'}]);
end

% ---------------------------------------------------------------------
function E = agregar(E, etiqueta, descripcion, tipo, flags)
k = numel(E) + 1;
E(k).etiqueta    = etiqueta;
E(k).descripcion = descripcion;
E(k).tipo        = tipo;
E(k).flags       = flags;
end
