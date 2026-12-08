DROP POLICY IF EXISTS "Authenticated can view role_permissions" ON public.role_permissions;
CREATE POLICY "Users view own role permissions" ON public.role_permissions FOR SELECT TO authenticated
USING (public.has_role(auth.uid(), 'admin'::app_role) OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id = auth.uid() AND ur.role::text = role_permissions.role));

DROP POLICY IF EXISTS "Authenticated can view permissions" ON public.permissions;
CREATE POLICY "Users view permissions of own role" ON public.permissions FOR SELECT TO authenticated
USING (public.has_role(auth.uid(), 'admin'::app_role) OR EXISTS (SELECT 1 FROM public.role_permissions rp JOIN public.user_roles ur ON ur.role::text = rp.role WHERE rp.permission_id = permissions.id AND ur.user_id = auth.uid()));

DROP POLICY IF EXISTS "Anyone can record failed login attempts" ON public.failed_login_attempts;

DROP POLICY IF EXISTS "Authenticated can view shared logo assets" ON storage.objects;
CREATE POLICY "Staff can view shared logo assets" ON storage.objects FOR SELECT TO authenticated
USING (bucket_id = 'employee-photos' AND name LIKE 'logo-%' AND EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id = (select auth.uid())));