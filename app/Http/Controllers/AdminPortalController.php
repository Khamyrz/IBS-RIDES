<?php

namespace App\Http\Controllers;

use Illuminate\View\View;
use Symfony\Component\HttpKernel\Exception\NotFoundHttpException;

class AdminPortalController extends Controller
{
    private const ROLE_FOLDERS = ['CEO', 'AXMA', 'EXA', 'NAV', 'BCS', 'BNK'];

    public function home(): View
    {
        return view('admin.login', [
            'assetPrefix' => '',
            'pageTitle' => 'IBS-RIDES Administration',
        ]);
    }

    public function dashboard(): View
    {
        return view('admin.dashboard', [
            'assetPrefix' => '',
            'pageTitle' => 'Admin Dashboard · IBS-RIDES',
        ]);
    }

    public function page(string $role, string $page): View
    {
        $roleFolder = strtoupper($role);
        $pageKey = strtolower($page);
        $viewKey = $pageKey === 'top-up' || $pageKey === 'topup' ? 'top-up' : $pageKey;

        if (!in_array($roleFolder, self::ROLE_FOLDERS, true)) {
            throw new NotFoundHttpException();
        }

        $titles = [
            'dashboard' => $roleFolder.' Dashboard · IBS-RIDES',
            'accounts' => 'Accounts · IBS-RIDES',
            'cms' => 'CMS · IBS-RIDES',
            'setter' => 'Setter · IBS-RIDES',
            'topup' => 'Top up points · IBS-RIDES',
            'top-up' => 'Top up points · IBS-RIDES',
            'transactions' => 'Top-up transactions · IBS-RIDES',
            'for-approval' => 'Rider applications awaiting approval · IBS-RIDES',
        ];

        $isRolePage = $pageKey === 'dashboard'
            || ($roleFolder === 'NAV' && $pageKey === 'for-approval')
            || ($roleFolder === 'CEO' && in_array($pageKey, ['accounts', 'cms', 'setter', 'topup', 'top-up', 'transactions'], true));

        if (!$isRolePage) {
            throw new NotFoundHttpException();
        }

        $viewName = $roleFolder === 'NAV' && $pageKey === 'for-approval'
            ? 'admin.nav.For-Approval'
            : ($roleFolder === 'CEO' && $pageKey === 'cms'
                ? 'admin.ceo.Cms'
                : 'admin.'.strtolower($roleFolder).'.'.$viewKey);

        return view($viewName, [
            'assetPrefix' => '../',
            'pageTitle' => $titles[$pageKey],
        ]);
    }
}
